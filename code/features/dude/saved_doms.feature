Feature: A new dom shows at once

  @roster:saved
  Scenario: A new dom shows its emoji
    * > dude dom pond
      | 🐸 | pond |

  @roster:saved
  Scenario: A new dom is in the list of doms
    * > dude doms
      | 🐸 | pond |
      | ⛰ | hill |
