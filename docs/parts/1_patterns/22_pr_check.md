# PR check

`eli pr` checks a wip branch before it goes to a PR.

```
wip ──▶ eli pr ──▶ pr/<check> <what is wrong>
                   exit 1 on a finding, 0 when clean
```

## How it works

Run it on the wip branch. It sizes each branch against `origin/main`, or `main` when there is no origin.

- The current branch is wip: `pr/branch is moon, use wip`. A detached HEAD shows `detached`.
- The repo has main, wip and done only: `pr/branches moon is not main, wip or done`.
- A branch has fewer than 100 files and fewer than 5000 lines against main.
- A wip over the cap needs a done: `pr/size wip has 100 files and no done`.
- A done over the cap is a finding: `pr/size done has 5000 lines`.
- No main: `pr/main is missing`. Not in a work tree: `pr/repo is not a git repo`.

---

## When to use it

Before a PR. A big PR is hard to review. Cut it into a done, man, and the rug still ties the room together.

## Example

```
$ eli pr
pr/branches el, elita is not main, wip or done
```
