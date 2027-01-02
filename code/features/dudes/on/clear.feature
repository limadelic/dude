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

  @dude:bay.reed
  Scenario: A dude cuts its own nag with the number it saw
    * > dude nags
      | 1  ash.wren |
      | 2  bay.reed |
    * > dude nags rm 2
      | 2  bay.reed |
    * > dude nags
      | ash.wren |

  @dude:bay.reed
  Scenario: A dude can not cut the nag of another dude
    * > dude nags
      | 1  ash.wren |
      | 2  bay.reed |
    * > dude nags rm 1
      """
      nag 1 belongs to ash.wren, cut your own with: dude nags off
      """
    * > dude nags
      | 1  ash.wren |
      | 2  bay.reed |

  @dude:bay.reed
  Scenario: Nags off typed by a dude cuts only its own
    * > dude nags
      | 1  ash.wren |
      | 2  bay.reed |
    * > dude nags off
      | 2  bay.reed |
    * > dude nags
      | ash.wren |

  @dude:bay.sand
  Scenario: Nags off with no nag of its own cuts nothing
    * > dude nags
      | 1  ash.wren |
      | 2  bay.reed |
    * > dude nags off
    * > dude nags
      | 1  ash.wren |
      | 2  bay.reed |
