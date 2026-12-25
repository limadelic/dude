---
name: gito
description: Use when syncing .claude folders, dom branches or the dude repos
---
# Gito

## Map

| Dom | Folder | Remote | Branches | Visibility |
|---|---|---|---|---|
| dude | ~/.claude (~/dude is a symlink) | limadelic/dude | main, wip | public |
| quijote | ~/dev/.claude (link ~/dom/quijote) | msuarz/quijote | main, wip | private, msuarz only |
| elita | ~/dev/self/elita (link ~/dom/elita) | limadelic/dude | elita | public |
| ghost👻 | ~/dev/self/ghost (link ~/dom/ghost) | msuarz/ghost | main, wip | private, msuarz only |

## Rules

- Every wip branch always has an open PR into its dom branch (wip -> main for dude, elita_wip -> elita for elita). After a merge, cut a clean wip from the dom branch and open a new PR right away.
- elita: cut from main, never merges back. All work on elita_wip, elita_wip merges into elita. PRs are elita_wip -> elita.
- The work dom, its map row and its rules are in `silos/gito/doms.local.md`, which git ignores. Read it before any work on that dom, and never write its names in a tracked file.
- Public dude has no work content and no node content. Work goes to the work dom, node and mesh content goes to quijote.

## How

- Map first: every .claude folder, its remote, branch, dirty count, ahead and behind.
- Always use `git -C <folder>`. After a remote change, check `remote -v` in every folder.
- Commit on the dom branch, merge from the remote, push the dom branch.
- Before you open or edit a PR of a public repo: `ruby prcheck.rb REPO SHA BODY_FILE` (in this folder). It must print `clean`. The private words are in `silos/gito/private.local.md`, which git ignores: never commit that list.
- Move files with mv, never rm. Git is the backup, never /tmp. Commit the old copy before an edit.
