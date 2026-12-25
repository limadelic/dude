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
    * the screen shows
      """
      dude <usage>  # <line>
      """
    * the exit is 0

    Examples:
      | word  | usage                 | line                                   |
      | ls    | ls [FILTERS]          | List the dudes under their doms        |
      | dom   | dom NAME [COMMAND]    | List the dudes of a dom                |
      | dons  | dons                  | List each dom with its don             |
      | cores | cores [COMMAND]       | List the core dudes                    |
      | solos | solos [COMMAND]       | List the solo dudes                    |
      | idols | idols [COMMAND]       | List the idol dudes                    |
      | forks | forks [COMMAND]       | List the forks                         |
      | core  | core NAME [COMMAND]   | Show the core with that name           |
      | solo  | solo NAME [COMMAND]   | Show the solo with that name           |
      | idol  | idol NAME [COMMAND]   | Show the idol with that name           |
      | fork  | fork NAME [COMMAND]   | Show the forks with that name          |
      | nags  | nags [MESSAGE]        | List the dudes that wait for you       |
      | loops | loops                 | List the dudes with a loop             |
      | on    | [NAME] on             | Bring a dude back with his session     |
      | off   | [NAME] off            | Stop a dude and keep his session       |
      | sort  | dom NAME sort         | Sort the dudes of a dom, the don first |
      | eli   | eli [global\|pr\|local] | Lint the rules of the dudes          |
      | rm    | NAME rm               | Take a dude out                        |
      | -rm   | NAME -rm              | Bring back a dude that rm took out     |
      | color | [NAME] color [COLOR]  | Show or set the color of a dude        |
      | mv    | NAME mv NEW_NAME      | Give a dude a new name or a new dom    |
      | new   | new [NAME]            | Make a dude, a fork or a dom           |
      | role  | FILTERS role          | Print the role line of idols and cores |
      | gig   | FILTERS gig           | Print the gig line of solos            |
      | cat   | cat [SECTION]         | Print your local, or each CLAUDE.md    |
      | riley | [NAME] riley          | Print the riley of a dude              |
      | todo  | [NAME] todo           | Print the todos of a dude              |
      | rules | [NAME] rules          | Print the rules of a dude              |
      | plans | [NAME] plans          | Print the plans of a dude              |
      | bar   | bar [PIECE\|on\|off\|sort] | Print the bar or a piece, switch it |
      | global | global [SECTION]     | Print the global CLAUDE.md or one section of it |
      | local | local [SECTION]       | Print the local of this session or one section of it |
      | hooks | hooks [on\|off]       | Put the dude hooks in or out of settings.json |
      | yolo  | yolo [ARGS]           | Agent view with no permission prompts  |
      | doms  | doms                  | List doms: emoji, name, row count      |
      | alley-pr | alley-pr           | Create PR for current branch           |

  Scenario: Help of two words prints a line for each, in order
    * > dude help ls solos
    * the screen shows
      """
      dude ls [FILTERS]  # List the dudes under their doms
      dude solos [COMMAND]  # List the solo dudes
      """
    * the exit is 0

  Scenario: Help of a sentence word and a command word prints both lines
    * > dude help bar on
    * the screen shows
      """
      dude bar [PIECE|on|off|sort]  # Print the bar or a piece, switch it
      dude [NAME] on  # Bring a dude back with his session
      """
    * the exit is 0

  Scenario: Help of an unknown word among known ones prints the usage and fails
    * > dude help ls gecko
    * the output is empty
    * the error is one line "Usage: dude FILTERS [COMMAND]"
    * the exit is 1

  Scenario: Help of an unknown word prints the usage and fails
    * > dude help gecko
    * the output is empty
    * the error is one line "Usage: dude FILTERS [COMMAND]"
    * the exit is 1
