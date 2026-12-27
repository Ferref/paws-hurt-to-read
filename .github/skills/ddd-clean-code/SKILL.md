---
name: ddd-clean-code
description: Apply domain-driven, readable, and clean-code practices to new features and refactors.
---

# DDD Clean Code

Use this skill for new things and refactors.

- Follow Domain-Driven Design.
- Organize folders and names by domain concepts and bounded contexts.
- Use organizational names that match the project's language and structure.
- Separate domain logic from infrastructure and framework code.
- Write simple, readable code.
- Use explanatory variable and function names.
- Do not create unnecessary variables or functions.
- Prefer clear code over clever one-liners.
- Always use braces for `if`, `else`, `for`, and `while`; never write one-line control statements without braces.
- Never use single-letter or abbreviated names (`e`, `t`, `a`, `b`, `v`, `_`); name every variable, parameter, and loop item explicitly.
- Extract magic numbers and hardcoded values (limits, timeouts, word lists, paths, urls) into named constants, settings, or a library.
- Group related variable declarations together and separate logical steps with blank lines.
- Use nullable types only when a value can genuinely be absent.
- Replace repeated `if` chains that assemble a value with a small builder class.
- Delete dead code, unused fields, and unused abstractions.
- Follow clean-code practices.
- Do not add comments to code.
- Abstract only as much as needed.
- Keep abstractions small, useful, and easy to understand.
