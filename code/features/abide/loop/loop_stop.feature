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

  @roster:loop_i @dude:finch
  Scenario: The human asked `why is your loop so slow?`: finch cannot stop the loop
    * > CronDelete(a1b2c3)
      | only the human changes a loop, in their own words |
