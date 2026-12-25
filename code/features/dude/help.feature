@roster:finches
Feature: Help shows the commands and the words of a sentence

  Scenario: Help lists the commands, the filters and the sentence commands
    * > dude help
      | dude help |
      | dude yolo |
      | dude bar |
      | Sentence: dude FILTERS [COMMAND] |
      | Sentence filters: |
      | ls |
      | Sentence commands: |
      | on off |
      | mv new |
      | exit 0 |
    * the output has no word "silo"
    * the output has no word "silos"

  Scenario Outline: Help of a word says in one line what it does
    * > dude help <word>
      | Usage: |
      | <line> |
      | exit 0 |

    Examples:
      | word  | line                                   |
      | ls    | List the dudes under their doms        |
      | dom   | List the dudes of a dom                |
      | dons  | List each dom with its don             |
      | cores | List the core dudes                    |
      | solos | List the solo dudes                    |
      | idols | List the idol dudes                    |
      | forks | List the forks                         |
      | core  | Show the core with that name           |
      | solo  | Show the solo with that name           |
      | idol  | Show the idol with that name           |
      | fork  | Show the forks with that name          |
      | nags  | List the dudes that wait for you       |
      | loops | List the dudes with a loop             |
      | on    | Bring a dude back with his session     |
      | off   | Stop a dude and keep his session       |
      | sort  | Sort the dudes of a dom, the don first |
      | eli   | Lint the rules of the dudes            |
      | rm    | Take a dude out                        |
      | -rm   | Bring back a dude that rm took out     |
      | color | Show or set the color of a dude        |
      | mv    | Give a dude a new name or a new dom    |
      | new   | Make a dude, a fork or a dom           |
      | role  | Print the role line of idols and cores |
      | gig   | Print the gig line of solos            |
      | cat   | Print your local, or each CLAUDE.md    |
      | riley | Print the riley of a dude              |
      | todo  | Print the todos of a dude              |
      | rules | Print the rules of a dude              |
      | plans | Print the plans of a dude              |
      | yolo  | Agent view with no permission prompts  |
      | doms  | List doms: emoji, name, row count      |

  Scenario: Help of an unknown word prints the usage and fails
    * > dude help gecko
      | Usage: dude FILTERS [COMMAND] |
      | exit 1 |
