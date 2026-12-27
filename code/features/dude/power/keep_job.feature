Feature: Off and rm keep the color, label and order of a job

  @roster:switched @jobs:otter_keys
  Scenario: Off then on keeps the color and the label
    * > dude otter off
      | off: otter |
    * > dude otter on
      | on: otter |
    * > cat ~/.claude/jobs/7f1a2b20/state.json
      | "color":"green" |
      | "cwd":"/made/label  🎳" |
      | "originCwd":"/made/origin  🎳" |
    * > cat ~/.claude/jobs/7f1a2b20/order
      | 6 |

  @roster:switched @jobs:otter_keys
  Scenario: Rm then -rm keeps the color and the label
    * > dude otter rm
      | removed: otter |
    * > dude otter -rm
      | back: otter |
    * > cat ~/.claude/jobs/7f1a2b20/state.json
      | "color":"green" |
      | "cwd":"/made/label  🎳" |

  @roster:switched @jobs:otter_bare
  Scenario: Off then on keeps the label of a bare job
    * > dude otter off
      | off: otter |
    * > dude otter on
      | on: otter |
    * > cat ~/.claude/jobs/7f1a2b20/state.json
      | "cwd":"/made/label  🎳" |
