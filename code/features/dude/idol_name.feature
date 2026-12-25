@roster:benito
Feature: Dude idol name matches one idol

  Scenario: An idol name lists only that idol, not its dom clones
    * > dude idol benito
      | benito |
      | benito |

  Scenario: Forks of an idol name list the forks of its dom clones
    * > dude forks idol benito
      | elita |
      | elita.benito ⑂ sprout |
      | rec |
      | rec.benito ⑂ pup |

  Scenario: An idol glob lists the idols and their forks
    * > dude idols *benito*
      | benito |
      | benito |
      | elita |
      | elita.benito |
      | elita.benito ⑂ sprout |
      | rec |
      | rec.benito |
      | rec.benito ⑂ pup |
