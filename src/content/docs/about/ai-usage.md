---
title: AI usage and authorship
description: How Zov is developed
---

The human maintainer designs the language, compiler direction, and related
tooling, and reviews proposed changes with a chatbot or coding agent. An
agent implements substantial portions of the code, tests, documentation, and
other repository work under that human direction and review.

This describes how **Zov** is developed; calling it entirely human-written
or entirely AI-generated would obscure the actual roles.

> **Caution.**
>
> Human review is part of the process, not a guarantee that every
>   implementation detail is correct. Compiler soundness, security,
>   compatibility, and production claims require independent tests and
>   scrutiny.


When reporting a defect, include a compiler revision, platform, minimal
reproducer, expected behavior, and actual behavior —
[Contributing](../contributing/) has the full list.
