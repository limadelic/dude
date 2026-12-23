# Loops

Show the silos that run on a timer, and how often.

```
silos ──▶ dude loops ──▶ 1 dune.sage  period  prompt
                         2 reef.kelp  period  prompt
          reef.tide has no loop: it stays out
```

## How it works

A loop is a live cron job in a silo. `dude loops` asks `claude agents` for the live sessions, and keeps the cron jobs that belong to one of them.

The loops come as numbered rows: number, name, how often in plain words, and the prompt. A silo with no loop is not on the list.

Put a dom in front and the list gets small. `dude dom reef loops` numbers only the loops of the reef dom.

---

## When to use it

You want to know which silos wake up on their own, and what they do when they wake. The others just abide.

## Example

```
$ dude dom reef loops
1  reef.kelp  ...
```

See [[Nags]] for the silos that wait on you.
