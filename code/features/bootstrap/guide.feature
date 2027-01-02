@roster:whoami
Feature: Guide
  The book is the guide to dude, in chapters, for a new user.
  Dude guide opens the book with xvcd, a Ruby gem, a package that you install with gem install.

  Rule: Guide opens the guide of the book

    Scenario: Guide says the guide is open
      * > dude guide
        """
        the guide is open
        """

  Rule: Guide with no xvcd, or with words after it, is refused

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
