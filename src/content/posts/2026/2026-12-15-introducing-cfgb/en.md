---
title: My Blog Has Moved
slug: introducing-cfgb
publishedAt: "2026-12-15T21:54:50+09:00"
lead: >-
  I have moved my blog. The service it used to live on got caught up in a
  security and data leak incident, so I took the chance to get my own domain.
  While I was at it, I decided to keep the articles as plain Markdown text and
  build the site with CFGB, a static site generator.
---
These are especially turbulent times, and in the IT industry many of us are worn out by zero-day vulnerabilities and data leaks almost every day. Thank you for your hard work.

The blog service I used to use seems to have been caught up in one of those incidents, so I took the chance to get my own domain and moved my blog here. I have only written a few articles a year so far, but I hope to write a bit more here.

This blog uses CFGB. It has a pragmatic design that leaves to Cloudflare whatever Cloudflare can handle, and I chose it because it is simple yet capable.

* At its core, it is a static site generator
* It generates the site from Markdown in a Git repository (though it does not have to be Git)
* If you want previews, deploy them to Cloudflare Workers
* If you want an online editor, deploy that to Workers as well
* Access control is done by Cloudflare Access

What I write has value in itself, so I did not want it locked in a blog service or stored in some format other than text. The generated site can be published on GitHub Pages, and you do not need Cloudflare at first, so it is easy to get started.

...

Well, actually, I made it myself. Thanks to generative AI, I can now do one thing after another that I never had time for, and I am happy about that. I can even build blog software to my own taste like this.

In an age when most things can be built quickly, I think open source projects will have a hard time finding users. But I think that is fine. The open source products I have made have always been niche, and none of them became popular worldwide. But you could also say that because they were not popular, [they needed almost no maintenance](https://ymmt2005.dev/ja/posts/maintenance-free-software/) (in Japanese).

Even if you can build whatever you want, it is much easier when there are products and libraries to refer to. I expect that many open source products will increasingly serve only as references for people building their own software, and will be used as-is less and less.

So if you are interested, please take a look.

* <https://github.com/ymmt2005/cfgb>
