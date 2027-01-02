Feature: Command or text

  Rule: Free text that starts with a command word is a message

    @roster:sent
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
        | dew global warming report  | global warming report  |
        | dew pomo is closed         | pomo is closed         |
        | dew home_file is closed    | home_file is closed    |
        | dew tree is slow           | tree is slow           |
        | dew hooks are broken       | hooks are broken       |

    @roster:switched
    Scenario: A command with more words is a message, not the command
      * > dude otter off please now
        | “off please now” → sent to otter |
      * > dude otter on
        | otter is on already |

  Rule: A command that takes no name is refused after a name

    @roster:sent
    Scenario Outline: A command word after dew is refused, for <line>
      * > dude <line>
        """
        <out>
        """

      Examples:
        | line                 | out                         |
        | dew help             | help takes no name          |
        | dew tree             | tree takes no name          |
        | dew bar brain off    | bar brain off takes no name |
        | dew bar off          | bar off takes no name       |
        | dew bar on           | bar on takes no name        |
        | dew global shortcuts | global takes no name        |
        | dew local riley      | local takes no name         |
        | dew pomo break       | pomo takes no name          |
        | dew pomo long break  | pomo takes no name          |
        | dew help ls          | help takes no name          |
        | dew home_file x      | home_file takes no name     |
        | dew hooks            | hooks takes no name         |
        | dew tcr              | tcr takes no name           |

  Rule: A wrong color is not a message

    @roster:switched
    Scenario: A wrong color is not a message
      * > dude otter color gren
        | Usage: |
