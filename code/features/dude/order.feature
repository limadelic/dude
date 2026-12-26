@roster:ranked
Feature: Dudes show in one order

  Scenario: The don comes first, and each parent stands before its forks
    * > dude dom plum
      | plum |
      | plum ⑂ agate |
      | ant |
      | ant ⑂ moss |

  Scenario: Capitals come before small letters
    * > dude ls
      | plum |
      | plum ⑂ Zinc |
      | plum ⑂ agate |
      | Yew |
      | ant |
    * > dude forks
      | plum ⑂ Zinc |
      | plum ⑂ agate |
