@roster:switched
Feature: Words after a set are a message to its dudes

  Scenario: Each dude of the set gets the words
    * > dude dom elm please push your work
      | “please push your work” → sent to elm.fern |
      | “please push your work” → sent to elm.reed |

  Scenario: A dude that is off stays off
    * > dude finch hi there
      | finch is off |
    * > dude finch off
      | finch is off already |

  Scenario: When one dude does not get it, the others do
    * > dude gull heron hi there
      | gull: no answer from gull  |
      | “hi there” → sent to heron |

  Scenario: A message to all dudes is too wide
    * > dude ls hi there
      | that means more than one dude: name one |

  Scenario: Words to a name with no dude say how to make one
    * > dude hi there
      """
      no dude named hi, type: dude new hi, or dude help for the commands
      """

  Scenario: A command with more words is a message, not the command
    * > dude otter off please now
      | “off please now” → sent to otter |
    * > dude otter on
      | otter is on already |

  Scenario: Words to a fork name no dude has go to nobody, with quotes or without
    * > dude "otter ⑂ nope" hello there
      """
      no dude named otter ⑂ nope
      """
    * > dude otter ⑂ nope hello there
      """
      no dude named otter ⑂ nope
      """

  Scenario: A fork name no dude has is refused for each command
    * > dude "otter ⑂ nope" local
      | no dude named otter ⑂ nope |
    * > dude otter ⑂ nope off
      | no dude named otter ⑂ nope |
    * > dude otter ⑂ nope mv kat
      | no dude named otter ⑂ nope |
    * > dude otter ⑂ nope
      | no dude named otter ⑂ nope |

  Scenario: A wrong color is not a message
    * > dude otter color gren
      | Usage: |

  @claude:unsent
  Scenario: Words that do not arrive are a failure
    * > dude heron hi there
      """
      heron: the words did not arrive
      """

  @claude:held @jobs:heron_yolo
  Scenario: A dude with no prompts holds the words for a yes
    * > dude heron hi there
      """
      “hi there” → held by heron
      """
