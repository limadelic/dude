# dude

<a href="https://github.com/orgs/limadelic/projects/1?filterQuery=label%3A%22%E2%9C%B4%EF%B8%8F+dude%22"><img align="left" alt="board" src="https://img.shields.io/badge/board-dude-blue?logo=github"></a>

<!-- badges-start -->

[![cukes](https://limadelic.github.io/dude/main/cukes/badge.svg?v=52596515124)](https://limadelic.github.io/dude/main/cukes/report.html)
[![specs](https://limadelic.github.io/dude/main/specs/badge.svg?v=52596515124)](https://limadelic.github.io/dude/main/specs/specs.html)
[![lint](https://limadelic.github.io/dude/main/lint/badge.svg?v=52596515124)](https://limadelic.github.io/dude/main/lint/lint.html)
[![coverage](https://limadelic.github.io/dude/main/coverage/badge.svg?v=52596515124)](https://limadelic.github.io/dude/main/coverage/index.html)

<!-- badges-end -->

Give your Claude Code sessions a name, notes that survive a compact, and a bar that shows how full they are. A dude is a session you can close tonight and open tomorrow, and he still knows who he is and what he's working on.

```sh
gem install duder
dude new        # make a dude in this folder and start him
dude hooks on   # notes that survive a compact
dude bar on     # the bar: how full he is
dude yolo       # the agent view: open his row and talk to him
```

`dude new` and `dude yolo` run Claude Code with no permission prompts. Use them where you can live with that.

The guide starts here: [The Dude's Guide to Extreme Vibe Coding](https://xvcd.org/).

## Why

XP took what was good and did it all the time: pair on every line, test first, integrate all day. Extreme vibe coding does the same with an AI pair, with the governor off. Most vibe coding is coins in a claw machine: prompt, hope, throw it away, try again. A dude is a pair instead. He has a name, your rules and one job, and the two of you grow a way of working.

## Install

You need Ruby 3.3 or newer and [Claude Code](https://code.claude.com), installed, logged in and up to date (`claude update`).

```sh
gem install duder
```

The gem is `duder` and the command is `dude`.

## Meet the dude

```sh
dude new         # make a dude, his name is dude
dude ls          # see your dudes
dude yolo        # the agent view, with no permission prompts
dude off         # send him to sleep
dude on          # and back
dude help        # all the commands; the guide covers the ones you need
```

With no name, a command is about the dude called `dude`. For another one, say the name: `dude new walter`, `dude walter off`.

## Leave

```sh
dude off
gem uninstall duder
```

From the next release, the uninstall takes out what dude put in, and each dude you made and never wrote anything for. Your settings, your rules and your sessions stay. Nothing is deleted: it all moves to a temp folder, and the path is printed.

The dude abides.
