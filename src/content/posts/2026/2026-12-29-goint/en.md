---
title: Introducing goint
slug: goint
publishedAt: "2026-12-29T21:48:02+09:00"
topics: [go]
lead: >-
  Writing specs in natural language is easy, until you get to state
  transitions, where things start to smell fishy. So I took up Quint, also
  known as TLA+ with types, only to meet TypeScript and npm, with Java and TLC
  behind them. That is a bit much for someone who lives almost entirely in Go.
  So I made goint, a Go implementation that interprets Quint directly. Here is
  why I made it, what makes it fast, and whether you can trust it.
---
goint is a Go implementation of [Quint](https://github.com/quint-co/quint). Quint, in short, is [TLA+](https://github.com/tlaplus/) with types: a formal language in which you describe things like the state transitions of a protocol or races between processes, and then verify that they satisfy conditions called invariants and temporal properties.

Quint itself is written in TypeScript, and takes care of parsing, type checking and simulation. For model checking, it hands the parsed spec to [Apalache](https://apalache-mc.org/), which either checks it directly, or translates it to TLA+ for another model checker called TLC.

```mermaid
flowchart TD
    spec["Spec (.qnt)"] --> quint["Quint (TypeScript)<br/>parses, resolves names, checks types"]
    quint -->|"parsed spec as JSON"| apalache["Apalache (Java)<br/>translates to TLA+"]
    apalache -->|"--backend=apalache"| symbolic["Apalache checks it directly"]
    apalache -->|"--backend=tlc"| tlc["TLC (Java)<br/>checks by listing all states"]
    spec --> goint["goint (Go)<br/>from parsing to checking all states, in one process"]
```

As of v0.3, goint can do nearly everything that Quint + TLC can. Like TLC, it takes a finite model, with concrete values for its constants, and examines every state that can be reached. It does keep all states in memory, though, so there are gigantic models that only TLC can handle, since TLC can also use the disk.

Below I go into more detail, and into why I made it. If you just want to try goint, head straight to <https://github.com/ymmt2005/goint>.

## The trouble with specs

If you are a software engineer, you probably read a lot of specs, such as RFCs. You may well write a lot of them, too. Where it helps, their grammars and RPC interfaces are not in natural language, but in a format such as ABNF or OpenAPI.

Imagine if all those grammars and RPC interfaces were written in natural language instead. It would be inconvenient, and it is easy to see how many bugs would come from people reading them differently.

For example, take this endpoint, written in OpenAPI:

```yaml
paths:
  /pets:
    get:
      summary: List all pets
      operationId: listPets
      tags:
        - pets
      parameters:
        - name: limit
          in: query
          description: How many items to return at one time (max 100)
          required: false
          schema:
            type: integer
            format: int32
      responses:
        '200':
          description: A paged array of pets
          headers:
            x-next:
              description: A link to the next page of responses
              schema:
                type: string
          content:
            application/json:    
              schema:
                $ref: "#/components/schemas/Pets"
```

You would be in trouble if it were written in English like this:

> A GET request to /pets returns JSON of the type Pets with status 200. The request can have "limit" as a query parameter, an int32 that limits how many items to get. The maximum of limit is 100. The response has an "x-next" header, whose value is the URL of the next page.

Oh, you wouldn't? Fair enough. But formats like this are handy, and once you are used to them, there is no going back.

But I digress. This part is fine, really. It is easy to write by hand, and easy to read. It is when you try to describe the state transitions of a system or a protocol that things start to smell fishy. For a real example, let's look at [the spec for managing clusters in MOCO, a MySQL operator](https://github.com/cybozu-go/moco/blob/main/docs/clustering.md#possible-states).

> MySQLCluster can be one of the following states.
>
> The initial state is *Cloning* if `spec.replicationSourceSecretName` is set, or *Restoring* if `spec.restore` is set. Otherwise, the initial state is *Incomplete*.
>
> Note that, if the primary Pod is **ready**, the `mysqld` is assured writable. Likewise, if a replica Pod is ready, the `mysqld` is assured read-only and running replication threads w/o too much delay.
>
> 1. Healthy
>    1. All Pods are ready.
>
>    2. All replicas have no errant transactions.
>
>    3. All replicas are read-only and connected to the primary.
>
>    4. For intermediate primary instance, the primary works as a replica for an external `mysqld` and is read-only.
> 2. Cloning
>    * `spec.replicationSourceSecretName` is set.
>    * `status.cloned` is false.
>    * The cloning result exists and is not "Completed" *or* there is no cloning result and the instance has no data.
>    * (note: if the primary has some data and has no cloning result, the instance was used to be a replica and then promoted to the primary.)

And on and on it goes. Just defining the states looks like hard work. When does one state change into another? Do the invariants really hold? It does not inspire confidence. Frankly, I'm impressed that anyone managed to build this, and that it works. And I'm one of the people who built it.

## I started using Quint

TLA+ and Quint are tools for exactly this: writing such descriptions in a form that leaves no ambiguity. They can also verify invariants, or that a system eventually settles into some state, which gives you confidence that the spec is right.

TLA+ apparently first appeared in 1999, so it has been ready to use for a long time, and I knew that places like AWS use it in practice. Yet I must confess that I had never faced it properly. With efficiency as my excuse, I had always managed somehow, even when I wasn't too sure of myself, and those unfortunate successes kept me from learning it. ...And honestly, it really isn't easy to get into.

But at long last, I got off my backside and started using Quint at work. The reason is, yes, AI. That said, the main reason is not that AI writes it for me so that I don't have to learn it. It is that **once I had AI write my specs (design docs, to be precise), I got fed up with it spelling out every last detail in natural language**.

The thing about AI is that it never gets tired. Where a human would find it tedious and cut corners, it diligently does the work. Ask it for a review, and it will pursue minor issues until the end of time. Still, I hesitate to tell it to leave out the details. They aren't wrong, and if anything, what a program cannot express should be written down.

Right: the problem is that I was making it do this in natural language. Describe in a formal language which states a system can take and which conditions it must satisfy, and many good things happen:

* You no longer have to agonize over state transitions written in natural language
* A model checker verifies whether the invariants hold
* AI finds it easy to read and write
* As a result, you squash bugs before they happen, and quality goes up

And so, **I ran out of rational reasons not to do it**. There are many other formal languages, by the way, such as Lean and Alloy. I chose Quint because set theory and temporal logic suit the specs that I often write, and because it looked easier to use than TLA+.

## Why I made goint, and what makes it fast

Because soon after I started using Quint, these things began to bother me:

* It is written in TypeScript, and the first official choice is to install it with npm
* You get warnings about vulnerabilities in tar 7 from npm, but [moving to tar 8 breaks it](https://github.com/quint-co/quint/issues/2110)
* The TLC backend needs Java
* Every verification has to compile to TLA+ and start TLC
* TLC is slow

I develop almost entirely in Go, and want as few dependencies on other languages as possible. This is not just my personal taste, since the whole team would have to install them. Also, Go compiles fast, so even when developing with AI, I rarely wait for a build. With Quint, it is not at all rare for a verification to take minutes.

Now, I understand that speed was not a priority. Once you have formalized something, it doesn't change all that often. But then, there's no reason to put up with slow either, is there?

goint interprets Quint directly to verify a model. That alone saves the time to compile to TLA+ and to start the JVM, which makes it 3 seconds faster (on my machine). And that is just the warm-up. The real work is here:

* It turns the spec into Go functions before running it, and reuses results that it has computed once
* It lists states in parallel on all CPUs, and the workers don't wait for each other
* It compresses states with a Level-Order Unary Degree Sequence (LOUDS), and sorts new states to compare them with the known ones in one go
* For temporal properties, it avoids multiplying the states wherever it can

The charts below show the results. The details are on GitHub.

```mermaid
xychart-beta
    title "Time"
    x-axis "States of the model" ["5,208", "50,816", "296,448", "1,745,408"]
    y-axis "Seconds" 0 --> 20
    line "goint" [0.02, 0.05, 0.2, 1.6]
    line "Quint + TLC" [3.7, 3.7, 4.3, 8.6]
    line "Quint + TLC (512 MB heap)" [3.6, 3.8, 5.5, 19]
```

```mermaid
xychart-beta
    title "Peak memory"
    x-axis "States of the model" ["5,208", "50,816", "296,448", "1,745,408"]
    y-axis "MB" 0 --> 4000
    line "goint" [21, 41, 85, 186]
    line "Quint + TLC" [792, 915, 2584, 3763]
    line "Quint + TLC (512 MB heap)" [735, 857, 900, 967]
```

## Not just fast

### Mutants, to test your invariants

So you are told that your invariant holds. Don't relax just yet. Maybe you mistyped it, and it is simply always true.

This is why goint lets you put "mutants" into `goint.yaml`, which are deliberate mistakes in the spec:

```yaml
models:
  - module: tickets
    mutants:
      - name: a payment does not look for a seat
        breaks: neverOversold
        old: if (sold < SEATS) sold + 1 else sold
        new: sold + 1
```

`goint check` makes sure that the original spec is right, and also that the mutant breaks the invariant:

```console
$ goint check
[ok] tickets: holds (9 states)
[ok] tickets: mutant "a payment does not look for a seat" breaks neverOversold (9 states)
2 of 2 checks came out as they must
```

If there is an invariant that no mutant and no [variant](https://ymmt2005.github.io/goint/project.html#variants) breaks, that is an error. Each check is fast, so writing lots of them is no burden. In [the OAuth 2.1 / OpenID Connect example](https://github.com/ymmt2005/goint/tree/main/examples/oauth), 62 checks finish in about 0.5 seconds on my machine.

### Testing Go code against the spec

Even if the spec is right, the implementation may not follow it. With [the mbt package](https://pkg.go.dev/github.com/ymmt2005/goint/mbt), you can make test data straight from a Quint spec, and compare your implementation with it in an ordinary `go test`.

```go
for i, h := range mbt.Histories[state](t, mbt.Spec{File: "tickets_histories.qnt"}) {
	t.Run(fmt.Sprint(i), func(t *testing.T) {
		// step runs one step of the spec in the implementation, and compare compares the states of the two
		h.Replay(t, step, compare)
	})
}
```

goint examines all states of the module for the test, and picks a few short runs that together contain every kind of step that you specified. So you can also test orders that are easy to overlook, such as two people trying to buy the last seat at the same time. If the implementation forgets to check for a seat, this happens:

```text
state 4: the shop has sold 2, map[ann:Done bob:Done], want 1, map[ann:Done bob:Done]
```

For a complete example, visit <https://github.com/ymmt2005/goint/tree/main/examples/>.

For languages other than Go, you can do the same with the JSON that `goint generate` writes.

## Can you trust goint?

The reason to use a formal language is that you want a guarantee that your invariants and so on hold. If the tool itself had bugs, that would ruin everything.

I have confirmed that goint gives the same results as the original Quint, except for [what it does differently on purpose](https://github.com/ymmt2005/goint/blob/main/docs/differences.md). With Quint + TLC as the oracle, I compare the results for randomly generated specs and for models that really exist. See GitHub for the details.

In fact, it is good to have several independent implementations. With only one, bugs tend to survive in the places where Quint itself has not been formalized. Lean, for example, [welcomes independent implementations of its kernel](https://lean-lang.org/doc/reference/latest/Elaboration-and-Compilation/#The-Lean-Language-Reference--Elaboration-and-Compilation--The-Kernel):

> Lean's kernel is written in C++. There are independent re-implementations in [Rust](https://github.com/ammkrn/nanoda_lib) and [Lean](https://github.com/digama0/lean4lean), and the Lean project is interested in having as many implementations as possible so that they can be cross-checked against each other.

## What's next

While making goint, I went and found [all sorts of bugs in Quint](https://github.com/ymmt2005/goint/blob/main/docs/quint-issues.md), and now I'm wondering what to do about them. I may be able to build an implementation, but I'm an amateur when it comes to what a formal language should be, or to semantics, so I don't know the best way to report them.

Maybe in Discussions...?

We will maintain goint for as long as we use it ourselves. In the unlikely event that it gains users, I will have to reconsider what to do.
