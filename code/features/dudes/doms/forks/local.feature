Feature: Forks local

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

    @roster:roled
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

  Rule: A new fork starts with its own local

    @roster:movedkit
    Scenario: A new fork after the mv of its name starts with an empty local
      * > dude "otter ⑂ kit" mv "otter ⑂ pip"
        | otter ⑂ kit is otter ⑂ pip now |
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > dude "otter ⑂ kit" local
        """
        # otter ⑂ kit
        """

    @roster:kept
    Scenario: A local that was there before stays when a new fork takes its name
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
        """
        - riley: tune the kit
        """

    @roster:locals
    Scenario: On of a new fork finds it on
      * > dude otter new fork kit
        | 🔴 fig             |
        | ~otter            |
        | made: otter ⑂ kit |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
        """
        # otter ⑂ kit
        """
      * > dude otter ⑂ kit on
        | otter ⑂ kit is on already |

    @roster:forklocal
    Scenario: A new fork writes its local file with its name
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
        | # otter ⑂ kit |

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

    @roster:katlive
    Scenario: A live dude that is the short name of a fork prints the fork's todo lines
      * > dude kat todo
        | sam ⑂ kat |
        | 1  sheet: write it |

    @roster:forkshort @dude:lark
    Scenario: A full fork name before todo prints the todo of that fork
      * > dude "lark ⑂ local" todo
        """
        lark ⑂ local
        1  hum the local
        """

  Rule: A new fork gets its line in the Locals of its parent

    @roster:locals
    Scenario: A new fork of a parent gets its line in the Locals
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
        """
        # otter

        ## Locals

        - dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md
        - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
        - kit: ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
        """

    @roster:locals
    Scenario: New forks of two parents get a line, each in its parent
      * > dude ls -forks new fork kit
        | made: otter ⑂ kit |
        | made: lark ⑂ kit  |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
        """
        # otter

        ## Locals

        - dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md
        - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
        - kit: ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
        """
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.md
        """
        # lark

        ## Locals

        - dew: ~/fig/.claude/silos/lark/CLAUDE.local.dew.md
        - kit: ~/fig/.claude/silos/lark/CLAUDE.local.kit.md
        """

    @roster:locals
    Scenario: New forks in a dom get a line, each in its parent
      * > dude dom fig new fork kit
        | made: otter ⑂ kit |
        | made: lark ⑂ kit  |
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.md
        | - dew: ~/fig/.claude/silos/lark/CLAUDE.local.dew.md |
        | - kit: ~/fig/.claude/silos/lark/CLAUDE.local.kit.md |

  Rule: The Locals of a parent has numbers, rm 1 cuts the first

    @roster:locals
    Scenario: The Locals of a parent prints its items with numbers
      * > dude otter locals
        """
        otter
        1  dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md
        2  fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
        """

    @roster:locals
    Scenario: rm 1 cuts the first item of the Locals of a parent
      * > dude otter locals rm 1
      * > dude otter locals
        """
        otter
        1  fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
        """

  Rule: Rm and -rm of a fork change its line

    @roster:locals
    Scenario: Rm of a fork drops its line from the Locals of the parent
      * > dude otter ⑂ dew rm
        | removed: otter ⑂ dew |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
        """
        # otter

        ## Locals

        - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
        """

    @roster:locals
    Scenario: -rm puts the line of the fork back
      * > dude otter ⑂ dew rm
        | removed: otter ⑂ dew |
      * > dude otter ⑂ dew -rm
        | back: otter ⑂ dew |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
        | - dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md |
        | - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md |

    @roster:locals
    Scenario: -rm of a new fork puts its line back
      * > dude otter new fork kit
        | 🔴 fig             |
        | ~otter            |
        | made: otter ⑂ kit |
      * > dude otter ⑂ kit rm
        | removed: otter ⑂ kit |
      * > dude otter ⑂ kit -rm
        | back: otter ⑂ kit |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
        """
        # otter

        ## Locals

        - dew: ~/fig/.claude/silos/otter/CLAUDE.local.dew.md
        - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
        - kit: ~/fig/.claude/silos/otter/CLAUDE.local.kit.md
        """

    @roster:locals
    Scenario: A parent whose last fork is removed has no Locals section
      * > dude lark ⑂ dew rm
        | removed: lark ⑂ dew |
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.md
        """
        # lark
        """

  Rule: A moved fork takes its local

    @roster:folders
    Scenario: Mv of a fork of a removed parent moves its local too
      * > dude bay.reed rm
        | removed: bay.reed |
      * > dude bay.reed ⑂ tide mv crow dom bay
        | bay.reed ⑂ tide is crow now |
      * > cat ~/bay/.claude/dudes/crow/CLAUDE.local.md
        """
        # Bay tide
        """

  Rule: Mv of a fork renames its line and its local

    @roster:locals
    Scenario: Mv of a fork renames its line
      * > dude otter ⑂ dew mv otter ⑂ mist
        | otter ⑂ dew is otter ⑂ mist now |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
        """
        # otter

        ## Locals

        - mist: ~/fig/.claude/silos/otter/CLAUDE.local.mist.md
        - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
        """

    @roster:locals
    Scenario: Mv of a fork moves its local to the new name
      * > dude "otter ⑂ dew" set task write the sheet
      * > dude "otter ⑂ dew" mv "otter ⑂ mist"
        | otter ⑂ dew is otter ⑂ mist now |
      * > dude "otter ⑂ mist" local
        | task: write the sheet |

    @roster:locals
    Scenario: Mv of a new fork retitles its local
      * > dude otter new fork kit
        | 🔴 fig             |
        | ~otter            |
        | made: otter ⑂ kit |
      * > dude "otter ⑂ kit" mv "otter ⑂ pip"
        | otter ⑂ kit is otter ⑂ pip now |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.local.pip.md
        """
        # otter ⑂ pip
        """

    @roster:locals
    Scenario: Mv of a fork to a name of its own drops its line
      * > dude otter ⑂ dew mv crow
        | otter ⑂ dew is crow now |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
        """
        # otter

        ## Locals

        - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md
        """

    @roster:locals
    Scenario: Mv of a parent moves its fork lines to its new Locals
      * > dude otter mv wren
        | otter is wren now |
      * > cat ~/fig/.claude/silos/wren/CLAUDE.local.md
        | - dew: ~/fig/.claude/silos/wren/CLAUDE.local.dew.md |
        | - fog: ~/fig/.claude/silos/wren/CLAUDE.local.fog.md |

    @roster:locals
    Scenario: A new fork that gets a plain name is titled with it
      * > dude otter new fork kit
        | 🔴 fig             |
        | ~otter            |
        | made: otter ⑂ kit |
      * > dude "otter ⑂ kit" mv pip
        | otter ⑂ kit is pip now |
      * > cat ~/fig/.claude/dudes/pip/CLAUDE.local.md
        """
        # pip
        """

  Rule: A new fork beside a removed fork is made

    @roster:locals
    Scenario: A new fork of a parent with a removed fork is made
      * > dude otter ⑂ dew rm
        | removed: otter ⑂ dew |
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.local.md
        | - fog: ~/fig/.claude/silos/otter/CLAUDE.local.fog.md |
        | - kit: ~/fig/.claude/silos/otter/CLAUDE.local.kit.md |

    @roster:locals
    Scenario: A new fork of a dom with a removed fork is made
      * > dude otter ⑂ dew rm
        | removed: otter ⑂ dew |
      * > dude dom fig new fork kit
        """
        🔴 fig
          ~lark
          ~otter
        made: lark ⑂ kit
        made: otter ⑂ kit
        """

  Rule: Eli lists a fork under its full name

    @roster:checked
    Scenario: A fork with a bad local of its own is listed under its full name
      * > dude dom moth eli
        | moth.wasp ⑂ sting |

  Rule: A word that is no section goes to the fork as a message

    @roster:roled
    Scenario: A word after a fork that is no section is sent to the fork
      * > dude dom fig fork sprig notes
        | “notes” → sent to wren ⑂ sprig |

  Rule: A command word before todo is the section of the caller

    @roster:forkshort @dude:lark
    Scenario: A command word before todo is the caller's section, not a fork's
      * > dude local todo
        """
        ## Todo

        - sing the high notes
        """
