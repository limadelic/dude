# Caller

A verb with no name acts on the silo that calls it.

```
lark ⑂ sprig ──▶ dude todo ──▶ the todo of lark ⑂ sprig
```

## How it works

In a session, a verb with no set works on the session's own silo.

- `dude todo` shows the caller's [[Todo]]. `riley`, `rules` and `plans` do the same for their sections. The name line has the caller's color. When you give a name, the name line is plain.
- `dude color` prints the caller's color, and `dude color red` sets it, for the caller only. See [[Color]]. `dude silos color` is still a filter.
- `off` and [[Rm]] still need a name: `failed: rm needs a name`.
- With no session: `failed: no session`.
- A caller with no row: `No local for moth: ask silo to add your row.`

---

## When to use it

A silo wants to look at itself, and to type its own name each time is noise. Know thyself, dude.

## Example

```
$ dude todo
lark ⑂ sprig

- water the sprouts
```
