@roster:whoami
Feature: Guide
  Dude guide opens the guide of the book.

  Rule: Guide opens the guide of the book

    Scenario: Guide starts xvcd
      * > dude guide
        """
        the guide is open
        """

  Rule: With no xvcd or with words guide says so

    @xvcd:none
    Scenario: With no xvcd guide says what to install
      * > dude guide
        """
        no xvcd, run gem install xvcd
        """

    Scenario Outline: Guide takes no name and nothing after it, for <words>
      * > dude <words>
        """
        Usage: dude FILTERS [COMMAND]
        """

      Examples:
        | words       |
        | guide opus  |
        | guide --big |
