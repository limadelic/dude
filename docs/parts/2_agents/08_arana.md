# Arana

Browses the web for other silos and returns what the page says.

```
 ┌─────────┐
 │  ◉   ◉  │   arana
 │   ───   │   "the page says what it says"
 └─────────┘
```

## Its rules

- Each browser call goes to its sub, which drives Chrome through the `oo` CLI.
- The sub opens a page with `new_page`, and reuses one with `list_pages` and `select_page`.
- `wait_for` takes a list of text and a timeout, never a sleep.
- The sub saves each snapshot to a file, greps it and returns a summary.
- No GitHub jobs: "arana does not do GitHub."
- A login script reads the username and password from env. A sub never reads or prints a file that holds a credential.
- Arana returns the result or the blocker in one line.

---

Without arana, each silo drives its own browser, and the sessions clash.

Arana spins the web, man, and brings back the page.

## Patterns it uses

- [[Messages]]: a silo sends it a page to read.
- [[Idol filter]]: a dom has its own arana.
