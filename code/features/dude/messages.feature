@roster:switched
Feature: Words after a set are a message to its dudes

  Scenario: Each dude of the set gets the words
    * > dude dom elm please push your work
      | exit 0 |
    * the rows come in this order
      | dom elm: please push your work |
      | sent to elm.fern |
      | sent to elm.reed |
    * these dudes got a message
      | elm.fern | please push your work |
      | elm.reed | please push your work |

  Scenario: A dude that is off gets no message and stays off
    * > dude finch hi there
      | finch is off |
      | exit 0 |
    * no dude got a message
    * > dude finch off
      | finch is off already |

  Scenario: When one dude does not get it, the others do
    * > dude gull heron hi there
      | failed: gull: no answer from gull |
      | sent to heron |
      | exit 1 |
    * these dudes got a message
      | heron | hi there |

  Scenario: A message to all dudes is too wide
    * > dude ls hi there
      | failed: set too wide |
      | exit 1 |
    * no dude got a message

  Scenario: Words with no set show the usage
    * > dude hi there
      | Usage: |
      | exit 1 |
    * no dude got a message

  Scenario: A command with more words is a message, not the command
    * > dude otter off please
      | sent to otter |
      | exit 0 |
    * these dudes got a message
      | otter | off please |
    * > dude otter on
      | otter is on already |

  Scenario: A wrong color is not a message
    * > dude otter color gren
      | Usage: |
      | exit 1 |
    * no dude got a message

  Scenario: A command that fails sends no message
    * > dude otter mv dom gecko
      | unknown dom: gecko |
      | exit 1 |
    * no dude got a message

  Scenario Outline: A new solo with a wrong color makes nothing and sends nothing
    * > dude <sentence>
      | Usage: |
      | exit 1 |
    * no dude got a message
    * > dude dom elm
      | (robin) |
    Examples:
      | sentence                                   |
      | dom elm new solo robin color gren          |
      | dom elm new solo robin color               |
      | dom elm new solo robin color orange please |
      | new solo robin dom elm color gren          |

  Scenario: A word after forks is a message to the live forks only
    * > dude forks heron
      | forks: heron |
      | sent to jay ⑂ mist |
      | sent to jay ⑂ wick |
      | exit 0 |
    * these dudes got a message
      | jay ⑂ mist | heron |
      | jay ⑂ wick | heron |

  Scenario: Wake is a message to the dude, not a verb
    * > dude otter wake
      | sent to otter |
      | exit 0 |
    * these dudes got a message
      | otter | wake |
