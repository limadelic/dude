@roster:ranked
Feature: Silos show in one order

  Scenario: The don comes first, and each parent stands before its forks
    * > dude dom plum
    * the rows come in this order
      | plum         |
      | plum ⑂ agate |
      | ant          |
      | ant ⑂ moss   |

  Scenario: Capitals come before small letters
    * > dude silos
    * the rows come in this order
      | plum         |
      | plum ⑂ Zinc  |
      | plum ⑂ agate |
      | Yew          |
      | ant          |
    * > dude forks
    * the rows come in this order
      | plum ⑂ Zinc  |
      | plum ⑂ agate |
