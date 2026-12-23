# Lint

`npm run lint` keeps the code of eli small and plain.

```
code ──▶ prettier ──▶ eslint ──▶ jscpd ──▶ rubocop ──▶ exit 0
```

## How it works

- prettier: the format.
- eslint: a function has 5 lines or fewer, a file 100. Complexity 1, depth 2, 5 params, 80 characters on a line.
- eslint also stops a negated condition, a comment, an alias, a qualified name and an inline config.
- jscpd: no copy of 3 lines or 20 tokens.
- rubocop: the ruby step code of the cukes.

---

## When to use it

Before each commit. Five lines a function. Small code is just, like, easier, man.

## Example

```
"max-lines-per-function": ["error", { max: 5 }],
"complexity": ["error", 1],
```
