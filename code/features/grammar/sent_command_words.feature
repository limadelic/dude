@roster:sent
Feature: A command word after a dude's name is never sent to the dude as a message

  Scenario Outline: A command word after dew is refused, for <line>
    * > dude <line>
      """
      <out>
      """

    Examples:
      | line                 | out                                 |
      | dew help             | failed: help takes no name          |
      | dew tree             | failed: tree takes no name          |
      | dew bar brain off    | failed: bar brain off takes no name |
      | dew bar off          | failed: bar off takes no name       |
      | dew bar on           | failed: bar on takes no name        |
      | dew global shortcuts | failed: global takes no name        |
      | dew local riley      | failed: local takes no name         |
      | dew pomo break       | failed: pomo takes no name          |
      | dew pomo long break  | failed: pomo takes no name          |
      | dew help ls          | failed: help takes no name          |
      | dew home_file x      | failed: home_file takes no name     |
      | dew hooks            | failed: hooks takes no name         |
      | dew tcr              | failed: tcr takes no name           |

  Scenario Outline: Free text that starts with a command word is sent to dew, for <line>
    * > dude <line>
      """
      “<text>” → sent to dew
      """

    Examples:
      | line                       | text                   |
      | dew help me with the tests | help me with the tests |
      | dew sort the cards by date | sort the cards by date |
      | dew off you go now         | off you go now         |
      | dew new plan for today     | new plan for today     |
      | dew bar is empty, look     | bar is empty, look     |
      | dew bar is closed          | bar is closed          |
      | dew global warming         | global warming         |
      | dew global warming report   | global warming report   |
      | dew local is down          | local is down          |
      | dew pomo is closed         | pomo is closed         |
      | dew home_file is closed    | home_file is closed    |
      | dew tree is slow           | tree is slow           |
      | dew hooks are broken       | hooks are broken       |
