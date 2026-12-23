# Markdown

eli checks bullets, sections, steps, frontmatter and links in markdown.

```
markdown ──▶ eli ──▶ <file>:<line> <what is wrong>
```

## How it works

- Bullet: a list uses the right marker. A local uses `-` in Todo and Rules.
- Sections and steps: a key in the config sets the limit. Steps count bullets, paragraphs, tables and code.
- Step: a step has a cap of characters. A link counts only its label. A hard line break counts as one space.
- Frontmatter: it must parse. A description has 1024 characters or fewer. A skill name has 64, an agent name 256.
- Link: a link to a file or a folder that is not there is a finding. A web page, a heading or a link in code is clean.
- A CLAUDE.md gets links, `-` bullets and 200 characters. A local obeys the markdown rules too, and a riley has no cap.

---

## When to use it

On each skill, agent and CLAUDE.md. A long file costs context each time a silo loads it. A long step is a long walk for a short drink.

## Example

```
$ eli solo gito
gito/.claude/skills/gito/SKILL.md:9 step 542 > 255
```
