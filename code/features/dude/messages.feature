@roster:switched
Feature: Words after a set are a message to its silos

  Scenario: Each silo of the set gets the words
    * > dude dom elm please push your work
      | exit 0 |
    * the rows come in this order
      | dom elm: please push your work |
      | sent to elm.fern |
      | sent to elm.reed |
    * these silos got a message
      | elm.fern | please push your work |
      | elm.reed | please push your work |

  Scenario: A silo that is off gets no message and stays off
    * > dude silo finch hi there
      | finch is off |
      | exit 0 |
    * no silo got a message
    * > dude silo finch off
      | finch is off already |

  Scenario: When one silo does not get it, the others do
    * > dude silo gull silo heron hi there
      | failed: gull: no answer from gull |
      | sent to heron |
      | exit 1 |
    * these silos got a message
      | heron | hi there |

  Scenario: A message to all silos is too wide
    * > dude silos hi there
      | failed: set too wide |
      | exit 1 |
    * no silo got a message

  Scenario: Words with no set show the usage
    * > dude hi there
      | Usage: |
      | exit 1 |
    * no silo got a message

  Scenario: A command with more words is a message, not the command
    * > dude silo otter off please
      | sent to otter |
      | exit 0 |
    * these silos got a message
      | otter | off please |
    * > dude silo otter on
      | otter is on already |

  Scenario: A wrong color is not a message
    * > dude silo otter color gren
      | Usage: |
      | exit 1 |
    * no silo got a message

  Scenario: A command that fails sends no message
    * > dude silo otter mv dom gecko
      | unknown dom: gecko |
      | exit 1 |
    * no silo got a message

  Scenario Outline: A new solo with a wrong color makes nothing and sends nothing
    * > dude <sentence>
      | Usage: |
      | exit 1 |
    * no silo got a message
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
    * these silos got a message
      | jay ⑂ mist | heron |
      | jay ⑂ wick | heron |

  Scenario: Wake is a message to the silo, not a verb
    * > dude silo otter wake
      | sent to otter |
      | exit 0 |
    * these silos got a message
      | otter | wake |
