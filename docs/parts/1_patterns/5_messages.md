# Messages

Words after a set are a message to each silo in it.

```
dude dom elm please push your work
     └─set─┘ └───── message ─────┘
          ──▶ elm.fern
          ──▶ elm.reed
```

## How it works

Dude reads the set, then the rest of the words. When the words are not a command, they are a message. Dude shows the set and the words, then `sent to` for each silo.

- A silo that is off gets no message, and it stays off: `finch is off`.
- When one silo does not answer, the others still get it, and the exit code is 1.
- All silos is too wide: `failed: set too wide`.
- Words with no set show the usage.
- A command with more words is a message: `dude silo otter off please` sends "off please".
- A command that fails sends nothing. A wrong color is not a message.
- Words after `forks` go to the live forks only.
- `wake` is a message, not a verb.

## When to use it

You want to tell a group of silos the same thing at one time. [[Nags]] does it for the silos that wait on you. The dude does not shout at the whole bowling alley.

## Example

```
$ dude dom elm please push your work
dom elm: please push your work
sent to elm.fern
sent to elm.reed
```
