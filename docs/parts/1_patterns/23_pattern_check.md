# Pattern check

`eli solo|idol|fork <folder>` checks a folder against its pattern.

```
folder ──▶ eli solo ──▶ the files it misses, in pattern order
                        then the hits in the files it has
```

## How it works

A pattern names the files of a kind. `.eli.yml` sets them under `patterns:`.

- A solo has a CLAUDE.md, a skill and an agent of its name: `CLAUDE.md`, `.claude/skills/{name}/SKILL.md` and `.claude/agents/{name}.md`.
- An idol has a CLAUDE.md, and an agent in its home folder.
- A fork: each row in the Locals of the core has its own local. Each fork local gets the [[Local check]].
- A missing file comes first: `moon/ solo/claude has no file CLAUDE.md`. The hits in the files that are there come after.
- A file that is there is checked by its kind. See [[Markdown]].

---

## When to use it

After you make a silo. A silo with a missing file works without its rules, and nobody sees it. A solo with no skill is just a guy in a bathrobe.

## Example

```
$ eli fork moon
moon fork/local has no file CLAUDE.local.nova.md
moon fork/local has no file CLAUDE.local.sol.md
```
