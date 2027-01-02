Feature: A new fork sits beside its parent

  @roster:otterfig @jobs:otterblue
  Scenario: A new fork of a blue parent is listed with it and is blue
    * > dude otter new fork kit
      | made: otter ⑂ kit |
    * > dude ls
      """
      fig
        ~1  otter
        2  otter ⑂ kit
      """
    * > jq -r .color ~/.claude/jobs/1a2b3c4d/state.json
      """
      blue
      """
