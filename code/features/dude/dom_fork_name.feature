@roster:figforks
Feature: A dom and a fork name find the forks of that name in the dom and in its forked dom

  Scenario Outline: A dom and a fork name find the fork in the dom and in the forked dom
    * > dude dom fig <fork>
      | otter ⑂ feat |
      | reed ⑂ feat  |
      | (ibis ⑂ reed) |
      | (ibis)       |
    Examples:
      | fork      |
      | fork feat |
      | fork fe*  |

  Scenario: The dom of the fork decides, not the dom of its parent
    * > dude dom fig fork feat
      | crow ⑂ feat |
    * > dude dom plum fork feat
      | (crow ⑂ feat) |
