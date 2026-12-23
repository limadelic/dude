# Idol filter

`idol <role>` lists every idol with that role. A full name lists only that idol.

```
dude idol finch      ──▶ fig.finch, dev.finch
dude idol fig.finch  ──▶ fig.finch
```

## How it works

An idol is a persona for a role. A dom can have its own idol of the role, like `fig.finch`.

- `dude idol finch` lists every idol with the role finch.
- `dude idol fig.finch` lists only that idol.
- `dude idol benito` lists only the idol named benito, not its dom idols. A glob, `dude idols *benito*`, lists them all.
- With `forks`, in either order, it lists their forks: `dude idol finch forks` or `dude forks idol finch`. See [[Fork filter]].
- An idol with no forks lists `0 silos`.
- An unknown role fails: `no idol named gecko`. A core role is not an idol role: `dude core finch` fails with `no core named finch`.

---

## When to use it

One role lives in many doms, and a search by one name finds only one of them. Find each one of them. The dude has many faces, man, but one rug.

## Example

```
$ dude forks idol finch
fig.finch ⑂ sprig
dev.finch ⑂ mint
```
