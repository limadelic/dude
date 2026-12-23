# Minus

A minus word takes its matches out of a set.

```
dude silos -forks -*finch*
  silos  minus forks  minus *finch*  ──▶ fig.dash, fig.sage
```

## How it works

Put `-` in front of a filter word, and its matches go out: `-forks`, `-idols`, `-*finch*`.

- Minus words stack: `dude silos -forks -*finch*`.
- A minus word works before another filter: `dude dom fig -forks idols`.
- A minus word alone takes from all silos: `dude -forks`.
- `-fork` takes out the forks too.
- A minus word that is no filter shows the usage: `dude idols -gecko`.

---

## When to use it

The set is almost right, but it has a few silos you do not want. Mark them zero.

## Example

```
$ dude dom elm -idols
elm.wren
elm.moth
```

`elm.fern`, the idol, is out.
