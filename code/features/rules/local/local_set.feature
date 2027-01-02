Feature: Set writes or cuts a key line in the local of a dude

  @roster:whoami @dude:sprig
  Scenario: A key with words is added after the last line of the Todo
    * > dude set task write the sheet
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - riley: keep the sprouts in the light

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      - task: write the sheet
      """

  @roster:whoami @dude:sprig
  Scenario: A key that is already in the local is replaced where it stands
    * > dude set task write the sheet
    * > dude set task bake the bread
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - riley: keep the sprouts in the light

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      - task: bake the bread
      """

  @roster:whoami @dude:sprig
  Scenario: A key with off is cut from the local
    * > dude set task write the sheet
    * > dude set task off
      """
      2  task: write the sheet
      """
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - riley: keep the sprouts in the light

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      """

  @roster:whoami @dude:sprig
  Scenario: A key that is a command word is cut with off
    * > dude set mv write the sheet
    * > dude set mv off
      """
      2  mv: write the sheet
      """
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - riley: keep the sprouts in the light

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      """

  @roster:whoami @dude:sprig
  Scenario: The caller writes its own local when it names itself
    * > dude "lark ⑂ sprig" set task write the sheet
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - riley: keep the sprouts in the light

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      - task: write the sheet
      """

  @roster:whoami @dude:sprig
  Scenario: A caller that names another dude is refused with its own local
    * > dude heron set dew is down
      """
      you can only write your own local: ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """

  @roster:roled
  Scenario: A plain shell writes the local of another dude
    * > dude otter set dew is down
    * > dude otter local
      | dew: is down |

  @roster:whoami @dude:sprig
  Scenario: The riley is replaced where it stands like any other key
    * > dude set riley write the sheet
    * > dude set riley bake the bread
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - riley: bake the bread

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      """

  @roster:whoami @dude:sprig
  Scenario: A riley in capitals replaces the riley
    * > dude set riley write the sheet
    * > dude set Riley bake the bread
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - riley: bake the bread

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      """

  @roster:whoami @dude:sprig
  Scenario: The riley is not cut, the refusal says what to type
    * > dude set riley off
      """
      the riley is not cut, change it with: dude set riley WORDS
      """

  @roster:reader
  Scenario: A named dude with no Riley section gets one with the riley
    * > dude new walter
      | made: walter |
    * > dude walter set riley write the sheet
    * > cat .claude/dudes/walter/CLAUDE.local.md
      """
      # walter

      ## Riley
      - riley: write the sheet
      """

  @roster:plainlocal
  Scenario: A cut in a plain shell with no local above says how to start one
    * > dude set role off
      """
      no local here or above, start one with: dude set KEY WORDS
      """

  @roster:none
  Scenario: A key with words with no dude at all writes the local here and prints its path
    * > dude set todo x
      """
      ~/lane/CLAUDE.local.md
      """

  @roster:plum
  Scenario: A key with words in a plain shell writes the nearest local and prints its path
    * > cd ~/plum/figs
    * > dude set role nest
      """
      ~/plum/CLAUDE.local.md
      """
    * > cat ~/plum/CLAUDE.local.md
      """
      - water the sprouts

      ## Todo
      - role: nest
      """

  @roster:sent
  Scenario: A key with words after a name that is no dude is refused with that name
    * > dude brook set is down
      """
      no dude named brook
      """

  @roster:walters
  Scenario: A live dude with no row says it has no local
    * > dude walter mv sage
      | walter is walter1 now |
      | walter is sage now |
    * > dude sage local
      """
      sage has no local
      """
    * > dude sage set task write the sheet
      """
      sage has no local
      """
    * > dude sage todos rm 1
      """
      sage has no local
      """

  @roster:roled
  Scenario: A dude with no local file gets one with the key
    * > dude fig.dash set role nest
    * > cat ~/fig/.claude/silos/dash/CLAUDE.local.md
      """
      ## Todo
      - role: nest
      """

  @roster:reader
  Scenario: A named dude cuts a key that is a command word with off
    * > dude new walter
      | made: walter |
    * > dude walter set mv write the sheet
    * > dude walter set mv off
      """
      1  mv: write the sheet
      """
    * > cat .claude/dudes/walter/CLAUDE.local.md
      """
      # walter

      ## Todo
      """

  @roster:reader
  Scenario: A dude named with @ cuts a key that is a command word
    * > dude new walter
      | made: walter |
    * > dude @walter set task write the sheet
    * > dude @walter set task off
      """
      1  task: write the sheet
      """
    * > cat .claude/dudes/walter/CLAUDE.local.md
      """
      # walter

      ## Todo
      """

  @roster:reader
  Scenario: A named dude gets a key with words in its own local
    * > dude new walter
      | made: walter |
    * > dude walter set task write the sheet
    * > cat .claude/dudes/walter/CLAUDE.local.md
      """
      # walter

      ## Todo
      - task: write the sheet
      """

  @roster:reader
  Scenario: A named dude cuts a key with off from its local
    * > dude new walter
      | made: walter |
    * > dude walter set task write the sheet
    * > dude walter set task off
      """
      1  task: write the sheet
      """
    * > cat .claude/dudes/walter/CLAUDE.local.md
      """
      # walter

      ## Todo
      """

  @roster:whoami @dude:sprig
  Scenario: A key whose words start with off is written
    * > dude set task off the wall
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - riley: keep the sprouts in the light

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      - task: off the wall
      """

  @roster:reader
  Scenario: A set that names two dudes is refused and writes neither local
    * > dude new walter
      | made: walter |
    * > dude new wren
      | made: wren |
    * > dude walter set task write the sheet
    * > dude wren set task write the sheet
    * > dude walter wren set task bake the bread
      """
      that means more than one dude: name one
      """
    * > cat .claude/dudes/walter/CLAUDE.local.md
      """
      # walter

      ## Todo
      - task: write the sheet
      """
    * > cat .claude/dudes/wren/CLAUDE.local.md
      """
      # wren

      ## Todo
      - task: write the sheet
      """

  @roster:reader
  Scenario: A cut that names two dudes is refused and cuts neither local
    * > dude new walter
      | made: walter |
    * > dude new wren
      | made: wren |
    * > dude walter set task write the sheet
    * > dude wren set task write the sheet
    * > dude walter wren set task off
      """
      that means more than one dude: name one
      """
    * > cat .claude/dudes/walter/CLAUDE.local.md
      """
      # walter

      ## Todo
      - task: write the sheet
      """
    * > cat .claude/dudes/wren/CLAUDE.local.md
      """
      # wren

      ## Todo
      - task: write the sheet
      """
