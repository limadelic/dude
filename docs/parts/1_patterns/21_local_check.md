# Local check

`eli local` checks each local against the rules of its kind.

```
local ──▶ eli local ──▶ <file>:<line> <rule> <what is wrong>
                        exit 1 on a finding, 0 when clean
```

## How it works

`eli local [paths]` checks:

- Shape: the sections are `## Locals`, `## Riley`, `## Todo` and `## Rules`, in that order, each one time. A row sits under a section.
- Caps: 10 rows in Todo, 50 in Rules.
- Keyed rows: each row is `- <key>: <words>`. A key has 1 to 3 words, and a section uses a key one time.
- Line length: 200 characters for a row in Todo or Rules.
- Words: no date, no "the human", no swear word.
- Kind: an idol or a core has one role line. A core has a gig line, a fork has none. A Locals row is `- <fork>: <absolute path>`.

`eli rules local` prints the rules. [[Eli]] runs this check on each silo of a set.

---

## When to use it

After each edit to a local. A local that breaks its rules misleads the silo that reads it. A local with a date in it is a log, man. That is just, like, your opinion of yesterday.

## Example

```
$ eli local CLAUDE.local.md
CLAUDE.local.md:2 local/keylen key has more than 3 words
```
