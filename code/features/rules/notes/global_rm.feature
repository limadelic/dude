@roster:sections
Feature: Global cuts items of a section by number with rm

  @roster:globalcut
  Scenario: A numbered global section prints its items with their rows
    * > dude global cuts
      """
      # Cuts

      1  first
      2  second
         with a row
      3  third
      4  fourth
      """

  @roster:globalcut
  Scenario: rm cuts three numbers in any order and prints the path
    * > dude global cuts rm 4 1 3
      """
      ~/.claude/CLAUDE.md
      """
    * > dude global cuts
      """
      # Cuts

      1  second
         with a row
      """

  @roster:globalcut
  Scenario: rm of a bullet cuts its rows with it
    * > dude global cuts rm 2
      """
      ~/.claude/CLAUDE.md
      """
    * > cat ~/.claude/CLAUDE.md
      """
      # Cuts

      - first
      - third
      - fourth
      """

  @roster:globalcut
  Scenario: rm with no number says how to cut
    * > dude global cuts rm
      | rm takes item numbers, try: dude global cuts rm 1 |

  @roster:globalcut
  Scenario: A number that is not there cuts nothing
    * > dude global cuts rm 2 9
      | no item 9 in Cuts |
    * > cat ~/.claude/CLAUDE.md
      """
      # Cuts

      - first
      - second
        with a row
      - third
      - fourth
      """
