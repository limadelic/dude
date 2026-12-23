# Exit codes

eli exits 0 when clean, 1 for a finding, 2 for a broken file or config.

```
clean   ──▶ 0
finding ──▶ 1
broken  ──▶ 2
```

## How it works

- 0: no finding.
- 1: a finding, a missing file of a pattern, a missing fork local, a symlink loop in a walk.
- 2: a file that is not there or cannot be read, a config that does not parse or is not a map, a bad pattern entry, an unknown rule, a folder that cannot be read or entered.

`eli --help` reads `--help` as a file name: `no file --help`, exit 2.

---

## When to use it

In CI and in a hook. A script must know if the file or the setup is wrong, and text does not tell it. A 1 means fix the file. A 2 means fix the setup. Careful, man, there is a beverage here.

## Example

```
$ eli local /nope.md
no file /nope.md
$ echo $?
2
```
