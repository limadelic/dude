# Dom filter

`dom <name>` narrows a sentence to the silos of one dom.

```
dude dom elm rm
     └─set─┘ └ command: only on the silos of elm
```

## How it works

`dude dom zulu` lists the silos of the zulu dom, and no other. A command after it acts on those silos only: `dude dom elm rm`.

An unknown dom fails with exit code 1: `unknown dom: gecko`.

Many patterns start with it: [[Nags]], [[Loops]], [[Sort]], [[Eli]].

---

## When to use it

You have many doms, and a message to all silos reaches the wrong ones. You want to talk to one dom. This aggression will not stand, man, not in every dom.

## Example

```
$ dude dom zulu
```

It lists zulu, zulu.widget and zulu.gear. The silo yank is in another dom, so it is not in the list.
