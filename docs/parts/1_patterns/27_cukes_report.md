# Cukes report

The cukes workflow on GitHub publishes the HTML report of each run.

```
push ──▶ cucumber ──▶ report.html, cucumber.json
                  ──▶ badge, artifact
```

## How it works

- The dude workflow runs on a push to wip or done.
- A fake `claude` that exits 1 is on the path, so no cuke makes a real call.
- It runs `cucumber --tags 'not @wip and not @live'`.
- Cucumber writes the HTML report and a json file.
- On wip, the same run builds this book.
- A badges job publishes the report and its [[Badges]].
- The eli workflow also keeps `reports/` as the artifact `cukes-report-<run id>`.

---

## When to use it

Each push. A red run is hard to find in a long log. The report shows each scenario, green or red. The dude reads it, then he abides.

## Example

```
bundle exec cucumber --format progress \
  --format html --out reports/report.html \
  --format json --out reports/cucumber.json
```
