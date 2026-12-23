# Rules

`eli rules core|fork|local` prints the rules for that kind.

```
eli rules fork ──▶ one rule on each line, exit 0
```

## How it works

Each kind has the same row rules:

- Each ruling is one line: `- <key>: <clean words>`. A key is 1 to 3 words, used one time in its section.
- A row in Todo or Rules has 200 characters or fewer.
- No date, no "the human", no swearing.
- Todo has 10 rows or fewer. Rules has 50 rows or fewer.

Then each kind adds its own:

- core: it starts with `## Locals` when it has forks. Then `## Riley`, `## Todo` and `## Rules`.
- fork: it starts with `## Riley`. Each `[key]` in the riley or todo needs a Plans row under `plans/<fork>/`.
- local: the rules of both, and the role and gig lines.

The [[Local check]] applies these rules.

---

## When to use it

Before you edit a local. The rules live in code, and a guess from memory breaks them. Those are the rules, man. Not mine.

## Example

```
$ eli rules core
- Each ruling is one line: "- <key>: <clean words>".
- A key is 1 to 3 words.
```
