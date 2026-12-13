---
title: A Rootless Squid Container Image
slug: rootless-squid
publishedAt: "2021-03-07T23:56:06+09:00"
topics: []
summary: Want to run Squid, one of the most used HTTP proxies, as a container without root privileges? I could not find a Dockerfile for that, so I created one. You can find it on GitHub.
---
[Squid](http://www.squid-cache.org/) is one of the most used HTTP proxy.
I've been using it for years and now runs it on Kubernetes as a container.

Although there are many Dockerfiles for Squid, I could not find one that runs Squid as a non-root user.
So I created one.  You can find and use it on GitHub.

[ymmt2005/squid-container](https://github.com/ymmt2005/squid-container)
