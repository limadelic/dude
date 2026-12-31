Feature: New fork in the session of a dude makes a fork of that dude

  @roster:otterfig @jobs:otterblue @dude:otter
  Scenario: New fork in the session of a dude makes its fork
    * > dude new fork zorro
      | made: otter ⑂ zorro |
    * > dude ls
      """
      fig
        ~1  otter
        2  otter ⑂ zorro
      """
