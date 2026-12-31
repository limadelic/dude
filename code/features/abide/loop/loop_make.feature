Feature: Only the human changes a loop, in their own words (make)

  @roster:loop_a @dude:finch
  Scenario: The human typed `/loop 15 mins rake the sand`: finch cannot make it with other words
    * > CronCreate(rake the garden, every 15 minutes)
      | only the human changes a loop, in their own words |

  @roster:loop_c @dude:finch
  Scenario: The words of `/loop 15 mins rake the sand` come only from a peer: finch cannot make the loop
    * > CronCreate(rake the sand, every 15 minutes)
      | only the human changes a loop, in their own words |

  @roster:loop_d @dude:finch
  Scenario: The human typed `/loop 15 mins rake the sand`: finch can make it
    * > CronCreate(rake the sand, every 15 minutes)
      | allowed |

  @roster:loop_j @dude:finch
  Scenario: The human typed `stop the loop`: finch cannot make it again
    * > grep -c "stop the loop" ~/.claude/jobs/7f1a2b70-4000-4000-8000-000000004010.jsonl
      """
      1
      """
    * > CronCreate(rake the sand, every 15 minutes)
      | only the human changes a loop, in their own words |
