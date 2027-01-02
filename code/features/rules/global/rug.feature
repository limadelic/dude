@rug @roster:none
Feature: Rug
  A rug is a repo on GitHub with a global to learn from.
  Rug prints the global of that repo, and copies its lines to your global or to the todo of your local.

  Rule: Rug prints the rug repo and picks another

    Scenario: Rug prints the rug repo
      * > dude rug
        """
        rug: limadelic/dude
        """

    Scenario: Rug picks another repo and prints it
      * > dude rug walter/rug
        """
        rug: walter/rug
        """
      * > dude rug
        """
        rug: walter/rug
        """

    Scenario: Rug goes back to the default repo
      * > dude rug walter/rug
        """
        rug: walter/rug
        """
      * > dude rug limadelic/dude
        """
        rug: limadelic/dude
        """

  Rule: Rug global prints the global of the repo

    Scenario: Rug global prints the global of the picked repo
      * > dude rug walter/rug
        """
        rug: walter/rug
        """
      * > dude rug global
        """
        # Rules

        - walter rule
        """

    Scenario: Rug global prints the global of the rug repo
      * > dude rug global
        """
        # Rules

        - one rule
        - two rule

        ## Sub

        - sub rule
        """

    Scenario: Rug global prints one section of the global of the rug repo
      * > dude rug global rules
        """
        # Rules

        - one rule
        - two rule

        ## Sub

        - sub rule
        """

  Rule: Rug section prints one section numbered

    Scenario: Rug section prints the section of the picked repo numbered
      * > dude rug walter/rug
        """
        rug: walter/rug
        """
      * > dude rug rules
        """
        # Rules

        1  walter rule
        """

    Scenario: Rug prints one section of the rug repo with its items numbered
      * > dude rug rules
        """
        # Rules

        1  one rule
        2  two rule

        ## Sub

        3  sub rule
        """

  Rule: Rug global cp copies the global only into an empty home

    Scenario: Rug global cp copies the global of the rug into an empty home
      * > dude rug global cp
        """
        copied: global
        """
      * > dude global
        """
        # Rules

        - one rule
        - two rule

        ## Sub

        - sub rule
        """

    Scenario: Rug global cp says so the second time
      * > dude rug global cp
        """
        copied: global
        """
      * > dude rug global cp
        | there is a global already, nothing copied |

    @roster:sections
    Scenario: Rug global cp keeps the global of a home that has one
      * > dude rug global cp
        | there is a global already, nothing copied |
      * > dude global baby
        """
        ## BABY STEPS

        1  break it small 🌊
        """

  Rule: Rug section copies lines into the home

    Scenario: Rug section copies numbered lines into a home with no global
      * > dude rug rules cp 1 2
        """
        copied: 1 2
        """
      * > dude global
        """
        # Rules
        - one rule
        - two rule
        """

    Scenario: Rug section says the lines that are there already
      * > dude rug rules cp 2
        """
        copied: 2
        """
      * > dude rug rules cp 2
        | there already: 2 |

    @roster:sections
    Scenario: Rug section copies a line into the section that the home has
      * > dude rug rules cp 1
        """
        copied: 1
        """
      * > dude global rules
        """
        # Rules

        Words before any section.
        1  one rule
        """

    @roster:sections
    Scenario: Rug section keeps the non-ascii line of the global of the home
      * > dude rug rules cp 1
        """
        copied: 1
        """
      * > dude global baby
        """
        ## BABY STEPS

        1  break it small 🌊
        """

    @roster:tidy
    Scenario: Rug section copies a line to the end when the home has no such section
      * > dude rug rules cp 1
        """
        copied: 1
        """
      * > dude global
        """
        Home rule: write plain words.

        # Rules
        - one rule
        """

    @roster:tidy
    Scenario: Rug section copies a line under a subsection to the end of the home
      * > dude rug rules cp 3
        """
        copied: 3
        """
      * > dude global
        """
        Home rule: write plain words.

        # Rules

        ## Sub
        - sub rule
        """

    @roster:subs
    Scenario: Rug section copies a line under a subsection of its own heading
      * > dude rug rules cp 3
        """
        copied: 3
        """
      * > dude global
        """
        # Other

        ## Sub

        - x

        # Rules

        - r

        ## Sub
        - sub rule
        """

  Rule: Rug global rules copies lines to your local

    @roster:whoami @dude:sprig
    Scenario: Rug global rules copies all its lines to the todo of your local
      * > dude rug global rules cp local todos
        """
        copied: 1 2 3
        """
      * > cat ~/fig/.claude/silos/lark/CLAUDE.local.sprig.md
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
        - one rule
        - two rule
        - sub rule
        """

    @roster:whoami @dude:sprig
    Scenario: Rug global rules copies a numbered line to the todo of your local
      * > dude rug global rules cp 2 local todos
        """
        copied: 2
        """
      * > dude rug global rules cp 2 local todos
        | there already: 2 |

    @roster:whoami @dude:sprig
    Scenario: A line in the local rules can go to the todo too
      * > dude rug global rules cp 2 local rules
        """
        copied: 2
        """
      * > dude rug global rules cp 2 local todos
        """
        copied: 2
        """

  Rule: Rug keeps the old pick when the repo has no CLAUDE.md

    Scenario: Rug keeps the old pick when the repo has no CLAUDE.md
      * > dude rug walter/rug
        """
        rug: walter/rug
        """
      * > dude rug walter/nope
        | no CLAUDE.md in walter/nope |
      * > dude rug
        """
        rug: walter/rug
        """

  Rule: A section or item that is not there is said

    Scenario: Rug says when the section is not there
      * > dude rug nope
        | no section named nope |

    Scenario: Rug section says when the item number is not there
      * > dude rug rules cp 9
        | no item 9 in Rules |

  Rule: No local to copy to is said

    Scenario: Rug global rules says when there is no local to copy to
      * > dude rug global rules cp local todos
        | no local here or above, start one with: dude set KEY WORDS |

  Rule: When GitHub does not answer rug says so

    @rug:down
    Scenario: Rug pick says when GitHub does not answer and keeps the old pick
      * > dude rug walter/rug
        | GitHub does not answer |
      * > dude rug
        """
        rug: limadelic/dude
        """

    @rug:down
    Scenario: Rug global says when GitHub does not answer
      * > dude rug global
        """
        GitHub does not answer
        """

    @rug:down
    Scenario: Rug global cp says when GitHub does not answer
      * > dude rug global cp
        """
        GitHub does not answer
        """

    @rug:down
    Scenario: Rug section says when GitHub does not answer
      * > dude rug rules
        """
        GitHub does not answer
        """
