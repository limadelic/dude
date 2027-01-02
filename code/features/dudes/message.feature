Feature: Message
  Words after a name go to that dude as a message; a field is a word with a colon, like target:.
  A dude with a from takes words only from that dude.

  Rule: Words after a name go as a message

    @roster:sent
    Scenario Outline: Words after a name go to that dude
      * > dude <line>
        """
        “<text>” → sent to dew
        """

      Examples:
        | line                   | text                |
        | dew donny of           | donny of            |

  Rule: Words after a set go to each of its dudes

    @roster:switched
    Scenario: Each dude of the set gets the words
      * > dude dom elm please push your work
        | “please push your work” → sent to elm.fern |
        | “please push your work” → sent to elm.reed |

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

  @roster:talk
  Rule: The human can send words with no fields to any dude

    Scenario: A human with no session sends words with no fields and is not refused
      * > dude dune.reed hi there
        """
        “hi there” → sent to dune.reed
        """

  @roster:talk
  Rule: A dude with a from takes words and on only from that dude

    @dude:kid
    Scenario: A stranger's words to a dude with a from are refused
      * > dude dune.sage hi there
        """
        only dew talks to sage, send it to dew
        """

    @dude:kid
    Scenario: A stranger's on for a dude with a from is refused
      * > dude dune.sage on
        """
        only dew talks to sage, send it to dew
        """

  Rule: With no permission prompts, a dude holds the words for a yes

    @roster:switched @claude:held @jobs:heron_yolo
    Scenario: With no permission prompts, a dude holds the words for a yes
      * > dude heron hi there
        """
        “hi there” → held by heron
        """

  Rule: When one dude does not get the words, the others do

    @roster:switched
    Scenario: When one dude does not get it, the others do
      * > dude gull heron hi there
        | gull: no answer from gull  |
        | “hi there” → sent to heron |

  Rule: A dude that is off gets no words and stays off

    @roster:switched
    Scenario: A dude that is off stays off
      * > dude finch hi there
        | finch is off |
      * > dude finch off
        | finch is off already |

    @roster:diedon
    Scenario: A message to a dude whose session ended says it is off
      * > dude wren the rug ties the room
        """
        wren is off
        """

  Rule: Words that do not arrive are a failure

    @roster:switched @claude:unsent
    Scenario: Words that do not arrive are a failure
      * > dude heron hi there
        """
        heron: the words did not arrive
        """

  Rule: Words to a name with no dude say how to make one

    @roster:switched
    Scenario: Words to a name with no dude say how to make one
      * > dude hi there
        """
        no dude named hi, type: dude new hi, or dude help for the commands
        """

  Rule: A fork name with no dude gets no words

    @roster:switched
    Scenario: Words to a fork name no dude has go to nobody, with quotes or without
      * > dude "otter ⑂ nope" hello there
        """
        no dude named otter ⑂ nope
        """
      * > dude otter ⑂ nope hello there
        """
        no dude named otter ⑂ nope
        """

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

  @roster:talk
  Rule: A role that needs fields refuses words with none

    @dude:kid
    Scenario: Words with no fields to a role that needs them are refused
      * > dude dune.reed hi there
        """
        reed only does charts, with target:, steps: and expected:
        """

  Rule: A message to all dudes is refused

    @roster:switched
    Scenario: A message to all dudes is too wide
      * > dude ls hi there
        | that means more than one dude: name one |
