@roster:sections @roster:globalcut
Feature: Rm

  Rule: A numbered section prints its items with their rows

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

  Rule: Rm cuts the numbers in any order and prints the path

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

  Rule: Rm of a bullet cuts its rows with it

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

  Rule: Rm with no number or a wrong one cuts nothing

    Scenario: rm with no number says how to cut
      * > dude global cuts rm
        | rm takes item numbers, try: dude global cuts rm 1 |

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
