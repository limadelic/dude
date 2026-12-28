Feature: Edit writes or cuts a key line in the local of a dude

  @roster:whoami @dude:sprig
  Scenario: A key with words is added after the last line of the Todo
    * > dude edit task write the sheet
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - keep the sprouts in the light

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
    * > dude edit task write the sheet
    * > dude edit task bake the bread
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - keep the sprouts in the light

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
    * > dude edit task write the sheet
    * > dude edit task off
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - keep the sprouts in the light

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      """

  @roster:whoami @dude:sprig
  Scenario: The caller writes its own local when it names itself
    * > dude "lark ⑂ sprig" edit task write the sheet

  @roster:whoami @dude:sprig
  Scenario: A caller that names another dude is refused with its own local
    * > dude heron edit dew is down
      """
      you can only write your own local: ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """

  @roster:roled
  Scenario: A plain shell writes the local of another dude
    * > dude otter edit dew is down

  @roster:whoami @dude:sprig
  Scenario: The riley is refused for a caller
    * > dude edit riley is down
      """
      only the human writes the riley
      """

  @roster:whoami @dude:sprig
  Scenario: The riley is refused for a cut too
    * > dude edit riley off
      """
      only the human writes the riley
      """

  @roster:plainlocal
  Scenario: A key with words in a plain shell with no name fails with no session
    * > dude edit role nest
      """
      run this in a dude's session, with ! in front
      """

  @roster:sent
  Scenario: A key with words after a name that is no dude is refused with that name
    * > dude dew edit is down
      """
      no dude named dew
      """

  @roster:roled
  Scenario: A dude with no local file is refused with the missing text
    * > dude fig.dash edit role nest
      """
      No local for fig.dash: ask dude to add your row.
      """

  @roster:reader
  Scenario: A named dude gets a key with words in its own local
    * > dude new walter
      | made: walter |
    * > dude walter edit task write the sheet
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
    * > dude walter edit task write the sheet
    * > dude walter edit task off
    * > cat .claude/dudes/walter/CLAUDE.local.md
      """
      # walter

      ## Todo

      """

  @roster:whoami @dude:sprig
  Scenario: A key whose words start with off is written
    * > dude edit task off the wall
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - keep the sprouts in the light

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      - task: off the wall
      """
