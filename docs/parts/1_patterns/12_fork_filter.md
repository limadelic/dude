# Fork filter

`forks` and `fork <name>` narrow a set to the forks.

```
dude forks t*
  plum.finch ⑂ tern   yes: the fork name tern matches t*
  fig.finch ⑂ egret   no
```

## How it works

`dude forks` lists the forks. `dude fork feat` finds the fork named feat.

A fork is a silo whose row in the roster has a fork prop. A silo with `⑂` only in its name is not a fork. A live session with no row is not a fork.

After `forks`, a star matches the fork's own name: `dude forks t*` finds `plum.finch ⑂ tern`. It still matches the whole name: `dude forks plum*`. A [[Minus]] works too: `dude forks -t*`. Without the word `forks`, a star does not look at the fork name.

---

## When to use it

A fork does one feature, and its name gets lost among many silos. Find it by the name of the feature. It is, like, a whole other lane, man.

## Example

```
$ dude forks t*
plum.finch ⑂ tern
```
