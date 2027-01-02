Feature: Types
  A type, a name or a minus filter picks which dudes show.
  A removed fork shows only by its full name.

  Rule: Solos list only the solo dudes

    @roster:types
    Scenario: Solos list only the solo dudes
      * > dude solos
        | moss |
        | fern |

    @roster:nodom
    Scenario: Solos lists the dude with no dom
      * > dude solos
        """
          finch
        """

  Rule: Idols list the idol dudes and their forks

    @roster:types
    Scenario: Idols list the idol dudes and their forks
      * > dude idols
        | pine |
        | cedar |
        | cedar ⑂ birch |
        | cedar ⑂ fir |

  Rule: Forks list the forks of every type

    @roster:types
    Scenario: Forks list the forks of every type
      * > dude forks
        | 🌳 oak |
        | oak ⑂ bloom |
        | oak ⑂ sprout |
        | ~oak ⑂ thorn |
        | pine |
        | cedar ⑂ birch |
        | cedar ⑂ fir |

  Rule: Forks of a type or a dude list only their forks

    @roster:types
    Scenario: Forks of idols list only the idol forks
      * > dude forks idols
        | pine |
        | cedar ⑂ birch |
        | cedar ⑂ fir |

    @roster:figforks
    Scenario: Forks of a dude list only that dude's forks
      * > dude otter forks
        """
        🔴 fig
          otter ⑂ feat
        """

    @roster:figforks
    Scenario: Forks of a solo name list only that solo's forks
      * > dude forks solo otter
        """
        🔴 fig
          otter ⑂ feat
        """

  Rule: A name lists only that dude

    @roster:types
    Scenario: A fork name lists only that fork
      * > dude fork oak ⑂ sprout
        | 🌳 oak |
        | oak ⑂ sprout |

    @roster:types
    Scenario: A solo name in a dom lists that solo
      * > dude dom moss solo fern
        | moss |
        | fern |

    @roster:busy
    Scenario: A solo name lists only that solo
      * > dude solo otter
        """
        🎳 plum
          otter
        """

    @roster:finches
    Scenario: A dom filter with a dude name lists that dude
      * > dude dom fig fig.finch
        """
        🔴 fig
          ~fig.finch
        """

  Rule: A removed fork shows only by its full name

    @roster:types
    Scenario: Removed forks stay out of the dudes list
      * > dude ls
        | 🌳 oak |
        | oak |
        | oak ⑂ bloom |
        | oak ⑂ sprout |
        | moss |
        | fern |
        | pine |
        | cedar |
        | cedar ⑂ birch |
        | cedar ⑂ fir |

    @roster:types
    Scenario: A removed fork is found by its full name
      * > dude fork oak ⑂ thorn
        | 🌳 oak |
        | ~oak ⑂ thorn |

    @roster:locals
    Scenario: A dude named alone does not show its removed forks
      * > dude ls lark
        """
        🔴 fig
          ~lark
        """

    @roster:locals
    Scenario: A removed fork named after its parent shows too
      * > dude ls lark lark ⑂ dew
        """
        🔴 fig
          ~lark
          ~lark ⑂ dew
        """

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

  Rule: A minus filter takes its matches out before the next filter

    @roster:roles
    Scenario: A minus filter takes its matches out before the next filter
      * > dude dom fig -forks idols
        | fig |
        | fig.dash |
        | fig.finch |
        | fig.sage |

  Rule: A solo name that is no solo is refused

    @roster:types
    Scenario: A solo name of another type fails
      * > dude solo oak
        | no solo named oak |

  Rule: A minus with no filter after it prints the usage

    @roster:types
    Scenario: A minus word that is no filter shows the usage
      * > dude idols -gecko
        | Usage: dude FILTERS [COMMAND] |
