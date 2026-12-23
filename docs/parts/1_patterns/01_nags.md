# Nags

Show the human only the silos that wait on them.

```
silos ──▶ dude nags ──▶ 1 bay.reed   permission
                        2 moss.pike  needs login
          bay.sand is idle: it stays out
```

## How it works

`dude nags` reads the live agents. A silo is a nag when it is blocked, or when it waits on a prompt. An idle silo is not a nag.

The nags come as numbered rows: number, name, age and detail.

Put a dom in front and the list gets small. `dude dom bay nags` numbers only the nags of the bay dom.

Put words after it and they go out as a message. `dude nags hi there` sends "hi there" to each nag and says `sent to` for each one. A silo that is not live is `off`.

---

## When to use it

Many silos run, and you want to know which ones wait on you. The nags need you. The rest abide.

## Example

```
$ dude nags hi there
nags: hi there
sent to bay.reed
sent to moss.pike
```
