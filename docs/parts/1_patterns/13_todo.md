# Todo

Print the todo lines of each silo in a set.

```
dude solos forks todo
  lark ⑂ trill
  - hum the scales
  wren ⑂ sprig
  - water the sprouts
```

## How it works

`dude <set> todo` reads the local of each silo in the set. It prints the name, then the lines of the Todo section.

- The word order is free: `dude todo solos` gives the same output.
- A fork prints its own todo, not the todo of its solo.
- A silo with no local, or with no todo, prints nothing.
- The verbs `riley`, `rules` and `plans` work the same way, each on its own section.
- A word after a fork that is no section verb is one of the [[Messages]].

---

## When to use it

Each silo keeps its work in its own local, so no one place shows it all. You want to see what each silo has to do. The dude has a lot of ins, a lot of outs.

## Example

```
$ dude dom fig fork sprig todo
wren ⑂ sprig

- water the sprouts
- call the yard
```
