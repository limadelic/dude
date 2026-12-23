# Badges

The README shows the cukes badge, made by CI, with a link to the report.

```
cucumber.json ──▶ badge/cukes ──▶ message, color
              ──▶ badge/make  ──▶ badge.json, report.html
```

## How it works

- `limadelic/badge/cukes` reads `cucumber.json` and gives the message and the color.
- `limadelic/badge/make` publishes `badge.json` and `report.html` with the label `cukes` and the cucumber logo.
- The README badge is a shields.io endpoint on `badge.json`. A click opens the [[Cukes report]].

---

## When to use it

On each README. Without it, you must open CI to see if the build is green. One look at the badge tells you if the build is green. That rug really ties the README together.

## Example

```
badge: https://img.shields.io/endpoint?url=<badge.json url>
link:  https://limadelic.github.io/eli/main/cukes/report.html
```
