Feature: Message

  Rule: Words after a name go as a message

    @roster:sent
    Scenario Outline: More than one word after a command word is sent to dew, for <line>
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

  Rule: A dude with no prompts holds the words for a yes

    @roster:switched @claude:held @jobs:heron_yolo
    Scenario: A dude with no prompts holds the words for a yes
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

  Rule: Words that do not arrive are a failure

    @roster:switched @claude:unsent
    Scenario: Words that do not arrive are a failure
      * > dude heron hi there
        """
        heron: the words did not arrive
        """

  Rule: A message to all dudes is refused

    @roster:switched
    Scenario: A message to all dudes is too wide
      * > dude ls hi there
        | that means more than one dude: name one |

  Rule: Words to a name with no dude say how to make one

    @roster:switched
    Scenario: Words to a name with no dude say how to make one
      * > dude hi there
        """
        no dude named hi, type: dude new hi, or dude help for the commands
        """

  Rule: A fork name with no dude is refused for words and commands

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

    @roster:switched
    Scenario: A fork name no dude has is refused for each command
      * > dude "otter ⑂ nope" local
        | no dude named otter ⑂ nope |
      * > dude otter ⑂ nope off
        | no dude named otter ⑂ nope |
      * > dude otter ⑂ nope mv kat
        | no dude named otter ⑂ nope |
      * > dude otter ⑂ nope
        | no dude named otter ⑂ nope |
