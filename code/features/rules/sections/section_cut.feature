Feature: Plans rm and rules rm cut the items with the numbers given

  @roster:planned
  Scenario: Plans rm cuts the plan with that number and the other stays
    * > dude lark plans
      """
      lark
      1  hall: how the lark hall is built, ~/.claude/plans/lark-hall.md
      2  moon: plans/moon.md
      """
    * > dude lark plans rm 1
    * > dude lark plans
      """
      lark
      1  moon: plans/moon.md
      """

  @roster:checked
  Scenario: Rules rm cuts the rule with that number and the others stay
    * > dude moth.gnat rules
      """
      moth.gnat
      1  tone: plain words
      2  scope: gnat only
      3  gig: plain words, one job.
      """
    * > dude moth.gnat rules rm 2
    * > dude moth.gnat rules
      """
      moth.gnat
      1  tone: plain words
      2  gig: plain words, one job.
      """
