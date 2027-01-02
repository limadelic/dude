Feature: Set and off touch one line of a key that stands in more than one section

  @roster:twice @dude:sprig
  Scenario: A key with words replaces only the line in Todo
    * > dude set task bake the bread
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - riley: keep the sprouts in the light

      ## Locals

      - task: keep the sheet in the drawer

      ## Rules

      - task: keep the sheet dry

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      - task: bake the bread
      """

  @roster:twice @dude:sprig
  Scenario: A key with off cuts only the line in Todo
    * > dude set task off
      """
      2  task: write the sheet
      """
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - riley: keep the sprouts in the light

      ## Locals

      - task: keep the sheet in the drawer

      ## Rules

      - task: keep the sheet dry

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      """

  @roster:twice @dude:sprig
  Scenario: Off typed twice says which line went each time
    * > dude local
      """
      # sprig

      ## Riley

      - riley: keep the sprouts in the light

      ## Locals

      - task: keep the sheet in the drawer

      ## Rules

      - task: keep the sheet dry

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      - task: write the sheet
      """
    * > dude set task off
      """
      2  task: write the sheet
      """
    * > dude set task off
      """
      1  task: keep the sheet in the drawer
      """

  @roster:twice @dude:sprig
  Scenario: A riley with words replaces only the line in Riley
    * > echo '- riley: water the sprouts twice' >> ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
    * > dude set riley water the sprouts at dawn
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      # sprig

      ## Riley

      - riley: water the sprouts at dawn

      ## Locals

      - task: keep the sheet in the drawer

      ## Rules

      - task: keep the sheet dry

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      - task: write the sheet
      - riley: water the sprouts twice
      """

  @roster:twice @dude:sprig
  Scenario: A riley with words in an empty Riley leaves the line in Todo
    * > printf '## Riley\n## Todo\n- riley: old\n' > ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
    * > dude set riley water the sprouts at dawn
    * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
      """
      ## Riley
      - riley: water the sprouts at dawn
      ## Todo
      - riley: old
      """
