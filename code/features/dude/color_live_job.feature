@roster:painted
Feature: Color takes the live job when an old job has the same session

  Scenario Outline: Color paints the live job and leaves the old <state> job
    Given an old <state> job "0ld0ld00" named "<name>" shares the session of "plum.wren"
    * the sessions are saved
    * > dude idol plum.wren color blue
      | exit 0 |
    * only the color of job "plum.wren" changed to "blue"
    * > dude dom plum
      | plum.wren | blue |

    Examples:
      | state | name |
      | stopped | plum.old |
      | working | plum.old |
