@roster:checked
Feature: Dude reads claude output as UTF-8 whatever the locale

  Scenario: A dude with a fork mark in its name is checked with no locale set
    Given the locale is unset
    * > dude moth.wasp ⑂ sting
      | ok state: done |
      | (Encoding) |
      | exit 1 |
