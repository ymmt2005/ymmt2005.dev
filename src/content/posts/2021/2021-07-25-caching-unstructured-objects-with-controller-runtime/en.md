---
title: Caching Unstructured Objects using controller-runtime
slug: caching-unstructured-objects-with-controller-runtime
publishedAt: "2021-07-25T20:20:55+09:00"
topics: [kubernetes, go]
lead: Did you know that the client from controller-runtime's manager does not cache objects represented as unstructured.Unstructured by default? That also means in-memory indexing does not work for them. Here is a short trick to enable caching, and an explanation of what is happening under the hood for those who want to know more.
---
This is a short blog to let you know that objects represented in [unstructured.Unstructured](https://pkg.go.dev/k8s.io/apimachinery/pkg/apis/meta/v1/unstructured#Unstructured) will _not_ be cached by the client returned from [manager.Manager](https://pkg.go.dev/sigs.k8s.io/controller-runtime/pkg/manager#Manager) by default.

**UPDATED on Jan. 9th, 2023**  
The trick described in this article is no longer needed for controller-runtime version 0.14.0 or later.
ref. [:sparkles: Add cluster.NewClientFunc with options by erikgb · Pull Request #2054 · kubernetes-sigs/controller-runtime](https://github.com/kubernetes-sigs/controller-runtime/pull/2054)

This also means that in-memory indexing and retrieving of unstructured objects will not work by default.

To enable caching for unstructured objects, define a custom function to create a client like this:

```go
func NewCachingClient(cache cache.Cache, config *rest.Config, options client.Options, uncachedObjects ...client.Object) (client.Client, error) {
	c, err := client.New(config, options)
	if err != nil {
		return nil, err
	}

	return client.NewDelegatingClient(client.NewDelegatingClientInput{
		CacheReader:       cache,
		Client:            c,
		UncachedObjects:   uncachedObjects,

		// THIS IS THE MAGIC
		CacheUnstructured: true,
	})
}
```

and give it when creating manager.Manager as follows:

```go
	mgr, err := ctrl.NewManager(ctrl.GetConfigOrDie(), ctrl.Options{
		NewClient:               NewCachingClient,
		...
```

Read the rest of the article if you'd like to know more about what's happening under the hood.

<!-- more -->

[controller-runtime][] is the runtime library of [kubebuilder][].
With controller-runtime and kubebuilder, a custom Kubernetes controller can be created easily thanks to their rich functionalities.

One of the functionalities in controller-runtime is to handle any kind of API resources using [unstructured.Unstructured][].
Unlike types defined in [k8s.io/api](https://pkg.go.dev/k8s.io/api), unstructured can represent any kind of resources because it internally holds an object as `map[string]interface{}`.

The following is an example of [Service][] represented in `unstructured.Unstructured`.

```go
	svc := &unstructured.Unstructured{}
	svc.SetGroupVersionKind(schema.GroupVersionKind{Version: "v1", Kind: "Service"})
	svc.SetNamespace("default")
	svc.SetName("test")
	svc.UnstructuredContent()["spec"] = map[string]interface{}{
		"selector": map[string]interface{}{"app": "sample"},
		"ports": []interface{}{
			map[string]interface{}{
				"name":       "https",
				"protocol":   "TCP",
				"port":       443,
				"targetPort": 8443,
			},
		},
	}
```

controller-runtime's [client.Client][client] can handle unstructured objects to create/update/delete resources in kube-apiserver.

To reduce the load of kube-apiserver, controller-runtime provides in-memory cache and indexing of objects.
Normally, the cache is used transparently via the client.Client object obtained through `Manager.GetClient`.

The culprit is the default implementation of creating the caching client.Client.
It is defined as [cluster.DefaultNewClient](https://github.com/kubernetes-sigs/controller-runtime/blob/v0.9.2/pkg/cluster/cluster.go#L259) as follows:

```go
func DefaultNewClient(cache cache.Cache, config *rest.Config, options client.Options, uncachedObjects ...client.Object) (client.Client, error) {
	c, err := client.New(config, options)
	if err != nil {
		return nil, err
	}

	return client.NewDelegatingClient(client.NewDelegatingClientInput{
		CacheReader:     cache,
		Client:          c,
		UncachedObjects: uncachedObjects,
	})
```

Let's see what is [client.NewDelegatingClientInput].

```go
type NewDelegatingClientInput struct {
	CacheReader       Reader
	Client            Client
	UncachedObjects   []Object
	CacheUnstructured bool
}
```

Voila!  `CacheUnstructured` is not specified, therefore it is off by default.

That's it.  Thanks for reading.

[controller-runtime]: https://github.com/kubernetes-sigs/controller-runtime
[kubebuilder]: https://github.com/kubernetes-sigs/kubebuilder
[unstructured.Unstructured]: https://pkg.go.dev/k8s.io/apimachinery/pkg/apis/meta/v1/unstructured#Unstructured
[Service]: https://kubernetes.io/docs/concepts/services-networking/service/
[client]: https://pkg.go.dev/sigs.k8s.io/controller-runtime/pkg/client
[client.NewDelegatingClientInput]: https://pkg.go.dev/sigs.k8s.io/controller-runtime/pkg/client#NewDelegatingClientInput
