# Local

A session finds its own local file from its folder.

```
session ──▶ folder ──▶ silos.json ──▶ CLAUDE.local.md
```

## How it works

At the start of a session, a hook gives dude the session and its folder. Dude finds the silo in silos.json, then its local, and prints `Your local: <path>.`

- A solo gets `CLAUDE.local.md` in its folder, also from a subfolder.
- A fork gets `CLAUDE.local.<fork>.md` in the same folder.
- A don gets the local in its dom folder. When the don has a home of its own, the home wins.
- An idol of a dom gets the local in its persona folder, `.claude/silos/<role>`, under the dom. The short folder wins over the full name, `<dom>.<role>`. Two idols of one role in two doms get two locals.
- An idol with no dom in its name gets the local in its home.

---

## When to use it

Each silo has its own state and rules, and it must find them with no help. The dude always knows where his rug is.

## Example

```
folder:     ~/zed/src
Your local: ~/zed/CLAUDE.local.md.
```
