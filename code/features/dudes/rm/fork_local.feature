@roster:ownhome
Feature: Rm keeps the local of a live fork where its dude is

  Scenario: A live fork keeps its local when its dude goes
    * > dude otter new fork kit
      | made: otter ⑂ kit |
    * > dude "otter ⑂ kit" set task write the sheet
    * > dude otter rm
      | removed: otter |
    * > cat ~/fig/.claude/dudes/otter/CLAUDE.local.kit.md
      | task: write the sheet |
    * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
      | No such file or directory |
