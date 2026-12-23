# Eli

Checks the locals of a set of silos and names the ones that fail.

```
 ┌─────────┐
 │  ◉   ◉  │   eli
 │    ─    │   "this local has a date, man"
 └─────────┘
```

## Its rules

- Eli checks the local file of each silo in the set.
- It shows only the silos that fail, under their dom, with eli's lines under each name.
- A fork with a bad local of its own shows its full name, like `moth.wasp ⑂ sting`. A fork with no local of its own is skipped.
- The last line is the count: how many fail, and how many have no local.
- One fail makes the exit code 1. No fail, exit 0.
- A filter with no match shows `0 silos`, exit 0.
- Eight checks run at the same time.
- No eli on the path: `eli: not found`.

The dude abides. A local with a date does not.

## Patterns it uses

- [[Nags]]: a dom in front narrows the set, as in `dude dom moth eli`.
