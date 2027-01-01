@roster:pending
Feature: Off and rm clear the nags and the loops of a set

  Scenario Outline: <command> clears the nags of the set
    * > dude dom bay nags <command>
      | 1  bay.reed |
      | needs login |
    * > dude nags
      | ash.wren |

    Examples:
      | command |
      | off     |
      | rm      |

  Scenario: Rm takes the number that the list of the set shows
    * > dude dom bay nags
      | 1  bay.reed |
    * > dude dom bay nags rm 1
      | 1  bay.reed |
      | needs login |
    * > dude nags
      | ash.wren |

  Scenario: With nags and loops, off clears the last one and the other narrows
    * > dude nags loops off
      | “remove Every 5 minutes check the tide” → sent to bay.reed |
    * > dude loops
      | bay.sand |
    * > dude nags
      | ash.wren |
      | bay.reed |

  Scenario: With loops and nags, off clears the last one and the other narrows
    * > dude loops nags off
      | 1  bay.reed |
      | needs login |
    * > dude nags
      | ash.wren |
    * > dude loops
      | bay.sand |
      | bay.reed |

  Scenario: -nags takes out the dudes that nag and lists the others
    * > dude dom bay -nags
      | 🌊 bay |
      | bay.sand |
