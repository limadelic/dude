# dude

<a href="https://github.com/orgs/limadelic/projects/1?filterQuery=label%3A%22%E2%9C%B4%EF%B8%8F+dude%22"><img align="left" alt="board" src="https://img.shields.io/badge/board-dude-blue?logo=github"></a>

<!-- badges-start -->

[![cukes](https://img.shields.io/endpoint?url=https%3A%2F%2Flimadelic.github.io%2Fdude%2Fwip%2Fcukes%2Fbadge.json&cacheSeconds=60)](https://limadelic.github.io/dude/wip/cukes/report.html)

<!-- badges-end -->

XP said: code review is good, so pair program all the time. Testing is good, so write tests first. Integration is good, so integrate continuously.

Extreme vibe coding (XVC) says the same thing about AI — lean into it completely. Take each XP practice and ask what it becomes when AI is fully in the loop. Not adapt it. Not water it down. Run it without the governor.

Most vibe coding is coins in a claw machine — prompt, hope, get something, throw it away, try again. No discipline, no repeatability, no quality floor.

In XVC, the Dude isn't a tool you prompt. It's the pair. A pair has opinions. A pair pushes back. A pair has a working style you develop together over time.

A dude is a Claude Code session with a name and one job. You close it, you open it tomorrow, and the dude is still there.

`dude` is the command that makes them, lists them and turns them on and off.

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
dude help        # every command; the guide covers the ones you need
```

With no name, a command is about the dude called `dude`. For another one, say the name: `dude new walter`, `dude walter off`.

`dude new` and `dude yolo` run Claude Code with no permission prompts. Use them where you can live with that.

## Read the guide

[The Dude's Guide to Extreme Vibe Coding](https://xvcd.org/) starts here and goes on from there.

## Leave

```sh
dude off
gem uninstall duder
```

From the next release, the uninstall takes out what dude put in, and each dude you made and never wrote anything for. Your settings, your rules and your sessions stay. Nothing is deleted: it all moves to a temp folder, and the path is printed.

The dude abides.
