Feature: Add
  Global add puts an item in its section.
  .eli.yml, the file of eli, names the sections in their order, so a new section goes in its place.

  Rule: An item goes in its section after the last item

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

  Rule: A section named in .eli.yml is made in its place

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

    @roster:globalplaces
    Scenario: A new section made before the first goes above it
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
    Scenario: A new section goes after the subsection of the one before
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

  Rule: Accents, dashes, emoji and dude names are kept as text

    @roster:globalutf
    Scenario: A title with an accent and text with a dash and an emoji are kept
      * > dude global Café add señor 🎪
        """
        ~/.claude/CLAUDE.md
        """
      * > cat ~/.claude/CLAUDE.md
        """
        # Rules

        - one

        # Café

        - café — ok
        - two
        - señor 🎪

        # Beta

        - three
        """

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

  Rule: A section in the file needs no good .eli.yml

    @roster:globalbroken
    Scenario: A section in the file gets its item when .eli.yml cannot be read
      * > dude global alpha add two
        """
        ~/.claude/CLAUDE.md
        """
      * > cat ~/.claude/CLAUDE.md
        """
        # Alpha

        - one
        - two
        """

  Rule: A section that is not in the file or in .eli.yml is refused

    @roster:globalbroken
    Scenario: A section not in the file is refused when .eli.yml cannot be read
      * > dude global nothing add five
        | cannot read ~/.claude/.eli.yml |
      * > cat ~/.claude/CLAUDE.md
        """
        # Alpha

        - one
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

  Rule: Add with no words says how to add

    @roster:globaladd
    Scenario: add with no words says how to add
      * > dude global beta add
        | add takes the words, try: dude global beta add WORDS |
