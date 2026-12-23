# Move

Move a silo to another dom.

```
dude silo wren mv plum
moved wren: dom/fig 🔴 → dom/plum 🎳
```

## How it works

`dude <silo> mv <dom>` moves the session to the folder of the dom, and shows the old and the new folder. The session keeps its history, also when it moves there and back. Then dude does a [[Sort]] of the new dom.

- The words `dom` and `fork` name the place: `mv dom fig fork feat` moves to `fig ⑂ feat`. A forked dom is a new place.
- A fork moves by its fork name: `dude fork dew mv plum`.
- A name with spaces needs no quotes.
- A silo that is in the dom already does not change: `wren is in plum already`.

These change nothing and give exit code 1:

- An unknown silo: `no silo named gecko`.
- An unknown dom: `unknown dom: gecko`.
- A removed dom: `failed: dom fig is removed`.

---

## When to use it

A silo grew into another job. Move it, and it keeps its memory. Still the dude, new lane.

## Example

```
$ dude silo wren mv plum
moved wren: dom/fig  🔴 → dom/plum  🎳
$ dude silo wren mv plum
wren is in plum already
```
