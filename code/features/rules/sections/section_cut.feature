Feature: Plans rm and rules rm cut the items with the numbers given

  @roster:plain
  Scenario: Plans rm cuts the item with that number
    * > dude dude plans rm 1
    * > dude dude plans
      | no plans |

  @roster:roled
  Scenario: Rules rm cuts the item with that number
    * > dude lark rules rm 1
    * > dude lark rules
      | no rules |
