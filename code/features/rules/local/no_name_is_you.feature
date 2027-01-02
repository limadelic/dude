Feature: No name is you

  Rule: A section verb with no name shows the caller's section

    @roster:whoami @dude:sprig
    Scenario Outline: A section verb with no name shows the caller's section
      * > dude <verb>
        """
        lark ⑂ sprig
        <line>
        """
      Examples:
        | verb  | line                                   |
        | todo  | 1  water the sprouts                  |
        | riley | - riley: keep the sprouts in the light |
        | plans | 1  plant the beans                    |

  Rule: With no dude in the session it is the section of dude

    @roster:plain
    Scenario Outline: A section of dude prints
      * > dude <word>
        """
        dude
        <line>
        """
      Examples:
        | word  | line             |
        | plans | 1  plan the night |
        | todos | no todos         |
        | riley | no riley         |

  Rule: A rules verb adds the global rules

    @roster:whoami @dude:sprig
    Scenario: A rules verb with no name adds the global rules that no local key has
      * > dude rules
        """
        lark ⑂ sprig
        1  keep the sprouts damp
        global
        - names: one word
        """

  Rule: A dude not in the roster with no local is told to start one

    @roster:whoami @dude:moth
    Scenario: A caller with no row and no local above is told to start one
      * > dude todo
        | no local here or above, start one with: dude set KEY WORDS |
