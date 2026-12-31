@roster:figforks
Feature: A dom and a fork name find the forks of that name in the dom and in its forked dom

  Scenario Outline: A dom and a fork name find the fork in the dom and in the forked dom
    * > dude dom fig <fork>
      """
      🔴 fig
        otter ⑂ feat
      fig ⑂ feat
        reed ⑂ feat
        crow ⑂ feat
      """

    Examples:
      | fork      |
      | fork feat |
      | fork fe*  |

  Scenario: The fork of crow is in the dom fig ⑂ feat, so the dom plum does not list it
    * > dude dom plum
      | 🎳 plum |
      | crow    |
    * > dude dom fig fork feat
      | fig ⑂ feat  |
      | crow ⑂ feat |
    * > dude dom plum fork feat
      """
      """
