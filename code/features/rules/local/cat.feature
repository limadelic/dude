@roster:whoami
Feature: Cat
  Cat prints all the rule files that the caller reads.

  Rule: Cat prints the files of rules that the caller reads

    @dude:heron
    Scenario: A solo's cat prints only its own local
      * > dude cat
        """
        # heron

        ## Rules

        - sing at dawn
        """

    @dude:moth
    Scenario: A caller not in the list of dudes gets each CLAUDE file up its folders
      * > cd ~/work/plot/bed
      * > dude cat
        """
        Contents of ~/.claude/CLAUDE.md:
        Home rule: write plain words.

        # Rules

        - names: one word

        Contents of ~/.claude/CLAUDE.local.md:
        Home local: keep the tide low.

        Contents of ~/work/plot/CLAUDE.md:
        Plot rule: water the beds first.

        Contents of ~/work/plot/bed/CLAUDE.local.md:
        Bed note: the bed is full.
        """

    Scenario: With no session, cat prints the chain of local files
      * > cd ~/work/plot
      * > dude cat
        """
        Contents of ~/.claude/CLAUDE.md:
        Home rule: write plain words.

        # Rules

        - names: one word

        Contents of ~/.claude/CLAUDE.local.md:
        Home local: keep the tide low.

        Contents of ~/work/plot/CLAUDE.md:
        Plot rule: water the beds first.
        """

  Rule: Cat with a section prints that section

    @dude:sprig
    Scenario Outline: Cat with a section prints that section of the caller
      * > dude cat <section>
        """
        lark ⑂ sprig
        <line>
        """

      Examples: riley, todo, plans
        | section | line                                   |
        | riley   | - riley: keep the sprouts in the light |
        | todo    | 1  water the sprouts                   |
        | plans   | 1  plant the beans                     |

    @dude:heron
    Scenario Outline: A fork's todo prints its todo, with or without cat
      * > dude <command>
        """
        lark ⑂ sprig
        1  water the sprouts
        """

      Examples: cat todo, todo
        | command             |
        | cat todo fork sprig |
        | todo fork sprig     |

  Rule: Cat of rules adds the global rules

    @dude:sprig
    Scenario: Cat of rules adds the global rules that no local key has
      * > dude cat rules
        """
        lark ⑂ sprig
        1  keep the sprouts damp
        global
        - names: one word
        """

  Rule: Cat of a dude with no local says so

    @dude:dusk
    Scenario: A dude with no local is told to ask dude for its row
      * > dude cat
        """
        No local for dusk: ask dude to add your row.
        """

  Rule: Cat of a set is refused

    Scenario: Cat after a set is refused
      * > dude dom fig fork sprig cat
        """
        cat takes no name
        """

    Scenario: Cat of a set gives the usage
      * > dude cat dom fig
        """
        Usage: dude FILTERS [COMMAND]
        """
