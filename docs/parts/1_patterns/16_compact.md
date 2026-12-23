# Compact

After a compaction, a silo gets one line: where its local is.

```
before:  The local at <path> holds all state.
after:   Your local: <path>.
```

## How it works

Before a compaction, the hook tells the summary: `The local at <path> holds all state.`, with the riley line.

After a compaction, `dude local` prints only one line, `Your local: <path>.`, and nothing more.

- A fork gets the local line of its parent.
- A session that uses the local of its don gets that line.

See [[Local]] for how dude finds the path.

---

## When to use it

The context is gone, but the state is in the local. The silo reads one line and knows where to go. The dude abides, also after a blackout.

## Example

```
Your local: ~/dune/.claude/silos/sage/CLAUDE.local.md.
```
