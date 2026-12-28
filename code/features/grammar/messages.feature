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
      | failed: gull: no answer from gull |
      | “hi there” → sent to heron |

  Scenario: A message to all dudes is too wide
    * > dude ls hi there
      | failed: that means more than one dude: name one |

  Scenario: Words with no set show the usage
    * > dude hi there
      | Usage: |

  Scenario: A command with more words is a message, not the command
    * > dude otter off please now
      | “off please now” → sent to otter |
    * > dude otter on
      | otter is on already |

  Scenario: A wrong color is not a message
    * > dude otter color gren
      | Usage: |

  @claude:unsent
  Scenario: Words that do not arrive are a failure
    * > dude heron hi there
      """
      failed: heron: the words did not arrive
      """

  @claude:held @jobs:heron_yolo
  Scenario: A dude with no prompts holds the words for a yes
    * > dude heron hi there
      """
      “hi there” → held by heron
      """
