Feature: Only the human changes a loop, in their own words (wake)

  @roster:loop_f @dude:finch
  Scenario: The human typed `/loop rake the sand` and later another message: finch can wake the loop again
    * > ScheduleWakeup(/loop rake the sand)
      | allowed |

  @roster:loop_h @dude:finch
  Scenario: The human typed `/loop rake the sand`: finch cannot wake itself with other words
    * > ScheduleWakeup(/loop rake the garden)
      | only the human changes a loop, in their own words |
