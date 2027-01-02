Feature: Own local

  Rule: A fork has a local of its own

    @roster:whoami @dude:sprig
    Scenario: A fork's cat prints only the fork's local
      * > dude cat
        """
        # sprig

        ## Riley

        - riley: keep the sprouts in the light

        ## Rules

        - keep the sprouts damp

        ## Plans

        - plant the beans

        ## Todo

        - water the sprouts
        """

    @roster:whoami @roster:roled
    Scenario: A fork name before local prints the local of that fork
      * > dude "wren ⑂ sprig" local
        """
        # sprig

        ## Todo

        - water the sprouts
        - call the yard
        ## Rules

        - keep it short
        """

    @roster:folders
    Scenario: A fork of a solo in a subfolder gets the fork local
      * > dude local < ~/fork_in_subfolder.json
        """
        Your local: ~/zed/CLAUDE.local.spark.md (fork of zed). Your parent's local is not yours.
        """

    @roster:folders
    Scenario: A fork of a don gets the fork local in the dom folder
      * > dude local < ~/fork_of_don.json
        """
        Your local: ~/bay/CLAUDE.local.tide.md (fork of bay.reed). Your parent's local is not yours.
        """

  Rule: A fork prints its own todo

    @roster:roled
    Scenario: A fork named alone prints its name and its todo lines, not its rules
      * > dude dom fig fork sprig todo
        | wren ⑂ sprig |
        | 1  water the sprouts |
        | 2  call the yard |

    @roster:roled
    Scenario: A fork of a solo prints its own todo lines, not the todo of its solo
      * > dude solos forks todo
        | lark ⑂ trill |
        | 1  hum the scales |
        | wren ⑂ sprig |
        | 1  water the sprouts |
        | 2  call the yard |

    @roster:roled @roster:katlive
    Scenario: A live dude that is the short name of a fork prints the fork's todo lines
      * > dude kat todo
        | sam ⑂ kat |
        | 1  sheet: write it |

    @roster:whoami @roster:forkshort @dude:lark
    Scenario: A full fork name before todo prints the todo of that fork
      * > dude "lark ⑂ local" todo
        """
        lark ⑂ local
        1  hum the local
        """

  Rule: Eli lists a fork under its full name

    @roster:checked
    Scenario: A fork with a bad local of its own is listed under its full name
      * > dude dom moth eli
        | moth.wasp ⑂ sting |

  Rule: A moved fork takes its local

    @roster:folders
    Scenario: Mv of a fork of a removed core moves its local to the new name
      * > dude bay.reed rm
        | removed: bay.reed |
      * > dude bay.reed ⑂ tide mv crow dom bay
        | bay.reed ⑂ tide is crow now |
      * > cat ~/bay/.claude/dudes/crow/CLAUDE.local.md
        """
        # Bay tide
        """

  Rule: A word that is no section goes to the fork as a message

    @roster:roled
    Scenario: A word after a fork that is no section verb is a message to the fork
      * > dude dom fig fork sprig notes
        | “notes” → sent to wren ⑂ sprig |

  Rule: A command word before todo is the section of the caller

    @roster:whoami @roster:forkshort @dude:lark
    Scenario: A command word before todo is the caller's section, not a fork's
      * > dude local todo
        """
        ## Todo

        - sing the high notes
        """
