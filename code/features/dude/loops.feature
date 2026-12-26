@roster:looped
Feature: Dude loops

  Scenario: The loops list the looped dudes
    * > dude loops
      """
      1  dune.sage  At 9:00 AM       sweep the dunes
      2  reef.kelp  Every 5 minutes  check the tide
      """

  Scenario: Ls loops lists the same loops
    * > dude ls loops
      """
      1  dune.sage  At 9:00 AM       sweep the dunes
      2  reef.kelp  Every 5 minutes  check the tide
      """

  Scenario: A dom lists its own loops
    * > dude dom reef loops
      """
      1  reef.kelp  Every 5 minutes  check the tide
      """

  Scenario Outline: A name lists the loops of that dude, for <line>
    * > dude <line>
      """
      1  dune.sage  At 9:00 AM  sweep the dunes
      """

    Examples:
      | line            |
      | dune.sage loops |
      | loops dune.sage |

  Scenario Outline: A wrong word after loops is refused, for <line>
    * > dude <line>
      """
      <out>
      """

    Examples:
      | line          | out                       |
      | loops nobody  | no dude named nobody      |
      | loops rm nope | loops error: no loop nope |
      | loops rm 9    | loops error: no loop 9    |
      | loops stopp   | no dude named stopp       |

  Scenario: Loops rm names each loop it removes
    * > dude loops rm 1 2
      """
      sent to dune.sage: remove At 9:00 AM sweep the dunes
      sent to reef.kelp: remove Every 5 minutes check the tide
      """

  Scenario: Loops off names each loop it removes
    * > dude loops off
      """
      sent to dune.sage: remove At 9:00 AM sweep the dunes
      sent to reef.kelp: remove Every 5 minutes check the tide
      """

  Scenario: Free words after loops go to each looped dude
    * > dude loops please stop now
      """
      “please stop now” → sent to reef.kelp
      “please stop now” → sent to dune.sage
      """
