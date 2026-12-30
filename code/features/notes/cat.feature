@roster:whoami
Feature: Cat prints the local files the caller reads

  @dude:heron
  Scenario: A solo's cat prints only its own local
    * > dude cat
      """
      # heron

      ## Rules

      - sing at dawn
      """

  @dude:sprig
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

  @dude:moth
  Scenario: A caller with no row gets the chain of local files
    * > cd ~/work/plot/bed
    * > dude cat
      """
      Contents of ~/.claude/CLAUDE.md:
      Home rule: write plain words.

      # Rules

      - keep the sprouts damp: twice a day
      - names: one word

      Contents of ~/.claude/CLAUDE.local.md:
      Home local: keep the tide low.

      Contents of ~/work/plot/CLAUDE.md:
      Plot rule: water the beds first.

      Contents of ~/work/plot/bed/CLAUDE.local.md:
      Bed note: the bed is full.
      """

  @dude:dusk
  Scenario: A caller with a row and no local file gets the ask from cat
    * > dude cat
      """
      No local for dusk: ask dude to add your row.
      """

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

  @dude:sprig @roster:whoami
  Scenario: Cat of rules adds the global rules that no local key has
    * > dude cat rules
      """
      lark ⑂ sprig
      1  keep the sprouts damp
      global
      - names: one word
      """

  @dude:heron
  Scenario Outline: A section verb with a filter prints the filtered dude, with or without cat
    * > dude <command>
      """
      lark ⑂ sprig
      1  water the sprouts
      """

    Examples: cat todo, todo
      | command             |
      | cat todo fork sprig |
      | todo fork sprig     |

  Scenario: Without a session cat prints the chain of local files
    * > cd ~/work/plot/bed
    * > dude cat
      """
      Contents of ~/.claude/CLAUDE.md:
      Home rule: write plain words.

      # Rules

      - keep the sprouts damp: twice a day
      - names: one word

      Contents of ~/.claude/CLAUDE.local.md:
      Home local: keep the tide low.

      Contents of ~/work/plot/CLAUDE.md:
      Plot rule: water the beds first.

      Contents of ~/work/plot/bed/CLAUDE.local.md:
      Bed note: the bed is full.
      """

  Scenario: After a set cat is refused, not sent
    * > dude dom fig fork sprig cat
      """
      cat takes no name
      """

  @dude:sprig
  Scenario: Me is no word
    * > dude me
      | Usage: dude FILTERS [COMMAND] |

  Scenario: Cat of a set gives the usage
    * > dude cat dom fig
      """
      Usage: dude FILTERS [COMMAND]
      """
