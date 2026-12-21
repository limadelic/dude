@roster:benito
Feature: Dude idol name matches one idol

  Scenario: An idol name lists only that idol, not its dom clones
    * > dude idol benito
      | benito         |
      | (elita.benito) |
      | (rec.benito)   |
      | exit 0         |

  Scenario: An idol glob lists the idol and its dom clones
    * > dude idols *benito*
      | benito       |
      | elita.benito |
      | rec.benito   |
      | exit 0       |
