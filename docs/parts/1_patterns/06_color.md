# Color

Paint each silo in a set.

```
dude idols *finch* color green
  plum.finch         ──▶ green
  fig.finch          ──▶ green
  plum.finch ⑂ tern  ──▶ green
  plum.wren: not in the set, stays default
```

## How it works

`dude <set> color <color>` paints each silo that the set shows, forks too. A set with `-forks` leaves the forks as they are.

The colors are red, blue, green, yellow, purple, orange, pink and cyan. `color default` clears the color.

- A wrong color shows the usage and paints nothing.
- A filter with no match shows `0 silos`.
- A silo with no session is named, `failed: no session: fig.lark`, and the others still take the color. The exit code is 1.

`color` is a filter too. `dude silos -color color green` paints each silo that has no color.

---

## When to use it

On the agents screen, many silos look the same. You want to tell them apart. Every silo gets its own rug.

## Example

```
$ dude idol fig.finch color green
$ dude idol fig.finch
fig.finch  green
```
