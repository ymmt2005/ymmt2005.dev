---
title: Split a string in C++11
slug: split-a-string-in-cpp11
publishedAt: "2016-01-17T10:51:34+09:00"
topics: []
summary: Need PHP's explode in C++? With C++11 it takes only a few lines. Here is a tiny function that splits a string by a delimiter, together with an example of how to use it. Simple and efficient, and nothing more to explain.
---
The example below works just like PHP's [explode](http://php.net/manual/en/function.explode.php).

```cpp
std::vector<std::string> tokenize(const std::string& s, char c) {
    auto end = s.cend();
    auto start = end;

    std::vector<std::string> v;
    for( auto it = s.cbegin(); it != end; ++it ) {
        if( *it != c ) {
            if( start == end )
                start = it;
            continue;
        }
        if( start != end ) {
            v.emplace_back(start, it);
            start = end;
        }
    }
    if( start != end )
        v.emplace_back(start, end);
    return v;
}
```

Usage:
```cpp
auto v = tokenize(" abc  def ", ' ');

v == std::vector<std::string>{"abc", "def"}; // true
```

Simple and efficient.
