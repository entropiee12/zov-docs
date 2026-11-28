---
title: Language overview
description: Syntax and project model
---

Zov files use the `.zov` extension. A module imports standard library code with `use std::io;` and exports an entry point with `export fn main() i32 = { ... };`. Statements end with semicolons; functions declare parameter and return types. The compiler checks types and borrows before generating C99.

```zov
use std::io;

export fn main() i32 = {
    let answer: i32 = 40 + 2;
    io::println("hello");
    return 0;
};
```

Explore the [positive tests](https://github.com/entropiee12/zov/tree/master/tests) for runnable examples and the [negative tests](https://github.com/entropiee12/zov/tree/master/tests/neg) for rejected programs. The precise language semantics should be checked against the compiler and its tests until a versioned language specification is published.
