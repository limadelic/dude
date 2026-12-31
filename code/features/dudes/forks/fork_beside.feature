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
    * > dude ls color forks
      | otter ⑂ kit |
