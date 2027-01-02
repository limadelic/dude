Feature: Dons
  Dons lists each dom with its don.

  Rule: Each dom shows its don

    @roster:finches
    Scenario: Each dom shows its emoji and its don
      * > dude dons
        | 🎳 plum |
        | 🔴 fig  |

    @roster:donned
    Scenario: A don in the list of dudes wins over the dom name
      * > dude dons
        | 🔴 fig.finch  |
        | 🎳 plum.finch |

    @roster:donned
    Scenario: A dom shows its don in the line of dons
      * > dude don fig
        | 🔴 fig.finch |

    @roster:finches
    Scenario: A dom with no don in the list of dudes shows its own name
      * > dude don plum
        | 🎳 plum |

    @roster:claimed
    Scenario: A dom with no don in the list of dudes takes the don its CLAUDE.md names
      * > dude dons
        | 🐜 ada |
        | 🐝 bee |

    @roster:claimed
    Scenario: A dom with a CLAUDE.md don shows it in the line of dons
      * > dude don ant
        | 🐜 ada |

    @roster:claimed
    Scenario: A dom with no CLAUDE.md don shows its own name
      * > dude don bee
        | 🐝 bee |

    @roster:branched
    Scenario: The don of a forked dom has no icon
      * > dude dons
        """
        🔴 fig.finch
        gnat
        robin
        🌳 oak.wren
        lark
        """

  Rule: -fork leaves out the lines of forks

    @roster:figforks
    Scenario: Dons with -fork lists the dons with no fork lines
      * > dude dons -fork
        | 🔴 otter |
        | 🎳 crow  |

    @roster:figforks
    Scenario: Dons without an opt word keep the fork lines
      * > dude dons
        | 🔴 otter     |
        | reed ⑂ feat |
        | 🎳 crow      |

  Rule: After nags, don keeps only the nags of that don

    @roster:donnagged
    Scenario: A don filter keeps the don that has a nag and drops the other nags
      * > dude nags don bay
        | 1  bay.reed |

  Rule: Wrong words are refused

    @roster:finches
    Scenario: An unknown dom is an error
      * > dude don nobody
        | unknown dom: nobody |

    @roster:finches
    Scenario: A bare don prints usage
      * > dude don
        | Usage: dude don DOM |

    @roster:donnagged
    Scenario: An unknown dom in the chain is an error
      * > dude nags don nobody
        | unknown dom: nobody |

    @roster:figforks
    Scenario: Dons with an unknown word prints the usage
      * > dude dons -bogus
        | Usage: dude FILTERS [COMMAND] |
