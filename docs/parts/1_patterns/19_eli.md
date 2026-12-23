# Eli

Check the locals of a set, and show only the silos that fail.

```
set ──▶ eli on each local ──▶ the silos that fail, by dom
                              N of M fail, K has no local
```

## How it works

`dude <set> eli` runs eli on the local file of each silo in the set.

- It shows only the silos that fail, under their dom, with eli's lines under each name.
- A fork with a bad local of its own shows its full name, like `moth.wasp ⑂ sting`. A fork with no local of its own is skipped.
- The last line is the count: how many fail, and how many have no local.
- One fail makes the exit code 1. No fail, exit 0.
- A filter with no match shows `0 silos`, exit 0.
- Eight checks run at the same time.
- No eli on the path: `eli: not found`.

A [[Dom filter]] in front narrows the set: `dude dom moth eli`.

---

## When to use it

Many silos edit their locals all day. One bad edit can break a local, and nobody sees it. Check that each one still keeps the rules of its kind. The dude abides. A local with a date does not.

## Example

```
$ dude solos eli
0 of 2 fail
```
