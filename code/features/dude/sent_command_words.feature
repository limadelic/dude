@roster:sent
Feature: A command word after a dude's name is never sent to the dude as a message

  Scenario Outline: A command word after dew is refused, for <line>
    * > dude <line>
      """
      <out>
      """

    Examples:
      | line                 | out                     |
      | dew help             | help takes no name      |
      | dew tree             | tree takes no name      |
      | dew pub              | pub takes no name       |
      | dew bar brain        | bar takes no name       |
      | dew bar off          | bar takes no name       |
      | dew bar on           | bar takes no name       |
      | dew global shortcuts | global takes no name    |
      | dew local riley      | local takes no name     |
      | dew pomo on          | pomo takes no name      |
      | dew help ls          | help takes no name      |
      | dew home_file x      | home_file takes no name |
      | dew hooks            | hooks takes no name     |
      | dew tcr              | tcr takes no name       |
      | dew unpub            | unpub takes no name     |
      | dew abided           | abided takes no name    |
      | dew sub              | sub takes no name       |
      | dew pub x            | pub takes no name       |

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
      | dew global warming news    | global warming news    |
      | dew local is down          | local is down          |
      | dew pomo is closed         | pomo is closed         |
      | dew home_file is closed    | home_file is closed    |
      | dew abide by the rules     | abide by the rules     |
      | dew hooks are broken       | hooks are broken       |
