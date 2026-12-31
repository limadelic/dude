@roster:sections
Feature: Global adds an item to a section with add

  @roster:globaladd
  Scenario: An item goes in a section that is there, after its last item
    * > dude global beta add five
      """
      ~/.claude/CLAUDE.md
      """
    * > cat ~/.claude/CLAUDE.md
      """
      # Alpha

      - one

      # Beta

      - two
      - five

      ## Beta sub

      - three

      # Gamma

      - four
      """

  @roster:globaladd
  Scenario: A section named in .eli.yml and not in the file is made in its place
    * > dude global delta add five
      """
      ~/.claude/CLAUDE.md
      """
    * > cat ~/.claude/CLAUDE.md
      """
      # Alpha

      - one

      # Delta

      - five

      # Beta

      - two

      ## Beta sub

      - three

      # Gamma

      - four
      """

  @roster:globaladd
  Scenario: A section in neither the file nor .eli.yml is refused
    * > dude global nothing add five
      | no section named nothing, name it first in ~/.claude/.eli.yml |
    * > cat ~/.claude/CLAUDE.md
      """
      # Alpha

      - one

      # Beta

      - two

      ## Beta sub

      - three

      # Gamma

      - four
      """

  @roster:globaladd
  Scenario: add with no words says how to add
    * > dude global beta add
      | add takes the words, try: dude global beta add WORDS |

  @roster:globaladd
  Scenario: Words with a dude name and rm in them are text
    * > dude global gamma add ask dude rm the old notes
      """
      ~/.claude/CLAUDE.md
      """
    * > cat ~/.claude/CLAUDE.md
      """
      # Alpha

      - one

      # Beta

      - two

      ## Beta sub

      - three

      # Gamma

      - four
      - ask dude rm the old notes
      """

  @roster:globalplaces
  Scenario: A region made before the first section goes above it
    * > dude global alpha add one
      """
      ~/.claude/CLAUDE.md
      """
    * > cat ~/.claude/CLAUDE.md
      """
      # Alpha

      - one

      # Beta

      - two

      ## Beta sub

      - three

      # Notes
      """

  @roster:globalplaces
  Scenario: A region made after a section with a sub-section goes after the sub-section
    * > dude global gamma add x
      """
      ~/.claude/CLAUDE.md
      """
    * > cat ~/.claude/CLAUDE.md
      """
      # Beta

      - two

      ## Beta sub

      - three

      # Gamma

      - x

      # Notes
      """

  @roster:globalplaces
  Scenario: An item goes in a section with a title and no items
    * > dude global notes add x
      """
      ~/.claude/CLAUDE.md
      """
    * > cat ~/.claude/CLAUDE.md
      """
      # Beta

      - two

      ## Beta sub

      - three

      # Notes
      - x
      """

  @roster:globalplaces
  Scenario: SECTION in other case than the title still finds the section
    * > dude global BETA add x
      """
      ~/.claude/CLAUDE.md
      """
    * > cat ~/.claude/CLAUDE.md
      """
      # Beta

      - two
      - x

      ## Beta sub

      - three

      # Notes
      """
