@roster:planned
Feature: Plan
  A plan is a file with notes for a job, and the Plans section of the local has a key with its path.
  Plan prints that file; it writes nothing.

  Rule: A dude prints the plan of its id

    Scenario: With no dude named, plan ID prints that plan
      * > dude plan hall
        """
        # Hall

        The hall has **two doors**.

        Each door opens on the lane.
        """

    Scenario: A dude named dude prints the plan of the Plans
      * > dude dude plan hall
        """
        # Hall

        The hall has **two doors**.

        Each door opens on the lane.
        """

    Scenario: A name after the id prints the plan of that dude
      * > dude plan hall lark
        """
        # Lark hall

        The lark hall has **one door**.
        """

  Rule: An id that is a command word or a name prints its plan

    Scenario: An id that is a command word prints its plan
      * > dude dude plan bar
        """
        # Bar

        The bar is poured by hand.
        """

    Scenario: An id that is the name of a dude prints its plan
      * > dude dude plan lark
        """
        # Lark

        The lark sings at dawn.
        """

    Scenario: A dude with no name takes a command word as the id
      * > dude plan bar
        """
        # Bar

        The bar is poured by hand.
        """

  Rule: A dom prints the plan of each dude with the id

    Scenario: A dom prints the name and the plan of each dude with the id
      * > dude dom fig plan hall
        """
        dude
        # Hall

        The hall has **two doors**.

        Each door opens on the lane.
        lark
        # Lark hall

        The lark hall has **one door**.
        """

  Rule: A short plan path is read from the folder of the local

    Scenario: A short plan path is read from the folder of the local
      * > dude lark plan moon
        """
        # Moon

        The moon is up at night.
        """

  Rule: A plan with no file says where it should be

    Scenario: Plan of a named dude with no file says where it goes
      * > dude dude plan matrix
        | no file at ~/.claude/plans/no-such-plan.md |

    Scenario: Plan with no name and no file says where it goes
      * > dude plan matrix
        | no file at ~/.claude/plans/no-such-plan.md |

  Rule: A wrong id, no id or two ids is refused

    Scenario: A plan with no id prints the usage line of a named dude
      * > dude dude plan
        | Usage: dude FILTERS [COMMAND] |

    Scenario: An id that is not in the Plans names no plan
      * > dude plan nope
        | no plan named nope |

    Scenario: A plan with no id prints the usage line
      * > dude plan
        | Usage: dude FILTERS [COMMAND] |

    Scenario: A dom where no dude has the id fails
      * > dude dom fig plan nowhere
        | no plan named nowhere |

    Scenario: An id that is rm names no plan of a dude
      * > dude lark plan rm
        | no plan named rm |

    Scenario: A plan with two ids prints the usage line
      * > dude plan hall moon
        | Usage: dude FILTERS [COMMAND] |
