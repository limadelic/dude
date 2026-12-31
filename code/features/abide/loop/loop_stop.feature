Feature: Only the human changes a loop, in their own words (stop)

  @roster:loop_b @dude:finch
  Scenario: The human typed `rake the sand` and no word of a loop: finch cannot stop a loop
    * > CronDelete(a1b2c3)
      | only the human changes a loop, in their own words |

  @roster:loop_e @dude:finch
  Scenario: The human typed `/loop 1 hour water the fern`: finch can stop the old one and make the new one
    * > CronDelete(a1b2c3)
      | allowed |
    * > CronCreate(water the fern, every 1 hour)
      | allowed |

  @roster:loop_g @dude:finch
  Scenario: The human typed `stop the loop`: finch can stop the loop
    * > CronDelete(a1b2c3)
      | allowed |

  @roster:loop_k @dude:finch
  Scenario: The human typed `dude loops 1 off`: finch can stop the loop
    * > grep -c "dude loops 1 off" ~/.claude/jobs/7f1a2b70-4000-4000-8000-000000004011.jsonl
      """
      1
      """
    * > CronDelete(a1b2c3)
      | allowed |

  @roster:loop_b @dude:finch
  Scenario: The human typed `rake the sand`: finch cannot stop a loop with `dude loops 1 off` in Bash
    * > Bash(dude loops 1 off)
      | only the human changes a loop, in their own words |
