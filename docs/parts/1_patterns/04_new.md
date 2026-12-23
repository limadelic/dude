# New

Make a silo with one sentence.

```
dude new solo robin dom fig color orange
         │    │         │         │
       shape name      dom      color
```

## How it works

`dude new solo <name> dom <dom>` makes a solo silo in the dom and says `made: <name>`.

The dom can come first: `dude dom fig new solo robin` makes the same silo. A color can go in the same sentence, in any order.

New changes nothing when it fails:

- The name is there already: `failed: otter is there already`.
- The dom is removed: `failed: dom fig is removed`.
- The color is wrong or has no value: the usage shows.

---

## When to use it

You need a new specialist. By hand, a silo takes many steps, and one is easy to miss. Here you give it a name, a dom and maybe a color. That is just, like, one line, man.

## Example

```
$ dude new solo robin dom fig color orange
made: robin
```
