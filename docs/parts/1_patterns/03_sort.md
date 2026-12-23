# Sort

Number the sessions of one dom on the agents screen, and leave the rest alone.

```
dude dom fig sort
  fig.finch ──▶ 1
  fig.heron ──▶ 2
  fig.wren  ──▶ 3
  robin, ant, fig.heron ⑂ feat: as they were
```

## How it works

`dude dom <dom> sort` takes the sessions of the dom, puts them in rank order, and gives them the numbers 1, 2, 3 on the agents screen.

A parent dom and a forked dom are other doms. Their numbers stay as they are. So `dude dom fig ⑂ feat sort` numbers only the sessions of the fork, and `dude dom fig sort` does not touch them.

---

## When to use it

The agents screen is a mess and you want one dom in order. Sort it. It really ties the room together.

## Example

```
$ dude dom fig sort
$ echo $?
0
```

After it, the agents screen shows fig.finch 1, fig.heron 2, fig.wren 3.
