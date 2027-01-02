Feature: Leave out

  Rule: A minus filter takes its matches out

    @roster:types
    Scenario: A minus filter takes its matches out
      * > dude idols -forks
        | pine |
        | cedar |

    @roster:mixed
    Scenario: A minus type takes that type out of a dom
      * > dude dom elm -idols
        | 🌳 elm |
        | elm |
        | elm.moth |
        | elm.wren |

    @roster:finches
    Scenario: A star with a dash takes out the names that match
      * > dude ls -*finch*
        | 🎳 plum |
        | plum |
        | otter |
        | 🔴 fig |
        | fig |
        | fig.heron |

    @roster:types
    Scenario: A minus with a gone fork takes it out
      * > dude forks -fork thorn
        | 🌳 oak |
        | oak ⑂ bloom |
        | oak ⑂ sprout |
        | pine |
        | cedar ⑂ birch |
        | cedar ⑂ fir |

  Rule: Two minus filters take out both

    @roster:roles
    Scenario: Two minus filters take out both
      * > dude ls -forks -*finch*
        | fig |
        | fig.dash |
        | fig.sage |

  Rule: A minus filter works before another filter

    @roster:roles
    Scenario: A minus filter works before another filter
      * > dude dom fig -forks idols
        | fig |
        | fig.dash |
        | fig.finch |
        | fig.sage |

  Rule: A minus with no filter after it prints the usage

    @roster:types
    Scenario: A minus word that is no filter shows the usage
      * > dude idols -gecko
        | Usage: dude FILTERS [COMMAND] |
