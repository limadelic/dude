@roster:whoami
Feature: Cat prints the local files the caller reads

  Scenario: A solo's cat prints only its own local
    * I am heron
    * > dude cat
    * the screen shows
      """
      # heron

      ## Rules

      - sing at dawn
      """
    * the exit is 0

  Scenario: A fork's cat prints only the fork's local
    * I am lark ⑂ sprig
    * > dude cat
    * the screen shows
      """
      # sprig

      ## Riley

      - keep the sprouts in the light

      ## Rules

      - keep the sprouts damp

      ## Plans

      - plant the beans

      ## Todo

      - water the sprouts
      """
    * the exit is 0

  Scenario: A caller with no row gets the chain of local files
    * I am moth
    * in the folder "work/plot/bed"
    * > dude cat
    * the screen shows
      """
      Contents of $HOME/.claude/CLAUDE.md:
      Home rule: write plain words.

      Contents of $HOME/.claude/CLAUDE.local.md:
      Home local: keep the tide low.

      Contents of $HOME/work/plot/CLAUDE.md:
      Plot rule: water the beds first.

      Contents of $HOME/work/plot/bed/CLAUDE.local.md:
      Bed note: the bed is full.


      """
    * the exit is 0

  Scenario: A caller with a row and no local file gets the ask from cat
    * I am dusk
    * > dude cat
      | No local for dusk: ask dude to add your row. |  |
    * the exit is 1

  Scenario Outline: Cat with a section prints that section of the caller
    * I am lark ⑂ sprig
    * > dude cat <section>
    * the screen shows
      """
      lark ⑂ sprig

      <line>
      """
    * the exit is 0

    Examples: riley, todo, rules, plans
      | section | line                         |
      | riley   | - keep the sprouts in the light |
      | todo    | - water the sprouts          |
      | rules   | - keep the sprouts damp      |
      | plans   | - plant the beans            |

  Scenario Outline: A section verb with a filter prints the filtered silo, with or without cat
    * I am heron
    * > dude <command>
    * the screen shows
      """
      lark ⑂ sprig

      - water the sprouts
      """
    * the exit is 0

    Examples: cat todo, todo
      | command             |
      | cat todo fork sprig |
      | todo fork sprig     |

  Scenario: Without a session cat prints the chain of local files
    * in the folder "work/plot/bed"
    * > dude cat
    * the screen shows
      """
      Contents of $HOME/.claude/CLAUDE.md:
      Home rule: write plain words.

      Contents of $HOME/.claude/CLAUDE.local.md:
      Home local: keep the tide low.

      Contents of $HOME/work/plot/CLAUDE.md:
      Plot rule: water the beds first.

      Contents of $HOME/work/plot/bed/CLAUDE.local.md:
      Bed note: the bed is full.


      """
    * the exit is 0

  Scenario: After a set cat is a message to the silo
    * > dude dom fig fork sprig cat
      | sent to lark ⑂ sprig |  |
      | exit 0 |  |
    * these silos got a message
      | lark ⑂ sprig | cat |

  Scenario: Me is no word
    * I am lark ⑂ sprig
    * > dude me
      | Usage: |
      | exit 1 |
