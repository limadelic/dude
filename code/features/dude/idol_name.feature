@roster:benito
Feature: Dude idol name matches one idol

  Scenario: An idol name lists only that idol, not its dom clones
    * > dude idol benito
      | benito         |
      | (elita.benito) |
      | (rec.benito)   |

  Scenario: Forks of an idol name list the forks of its dom clones
    * > dude forks idol benito
      | elita.benito ⑂ sprout |
      | rec.benito ⑂ pup       |
    * > dude idol benito forks
      | elita.benito ⑂ sprout |
      | rec.benito ⑂ pup       |

  Scenario: An idol glob lists the idol and its dom clones
    * > dude idols *benito*
      | benito       |
      | elita.benito |
      | rec.benito   |
