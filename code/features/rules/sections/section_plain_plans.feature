@roster:plainplans
Feature: A section of plain text has no items to cut by number

  Scenario: A cut by number in a plain section says there is no item
    * > dude dude plans
      """
      dude
      The plans are kept in the plans folder, one file each.
      """
    * > dude dude plans rm 1
      | no item 1 in Plans |
    * > dude dude plans
      """
      dude
      The plans are kept in the plans folder, one file each.
      """
