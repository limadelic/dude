Feature: Print

  Rule: Dude bar prints the bar the session drew

    @roster:barred
    Scenario: dude bar prints the saved bar of dude
      * > dude bar
        """
        🧠 █████░░░░ 🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░
        """

  Rule: Piece words print only those pieces

    @roster:barred
    Scenario Outline: dude bar <word> prints only the brain
      * > dude bar <word>
        """
        🧠 █████░░░░
        """

      Examples:
        | word    |
        | brain   |
        | context |

    @roster:barred
    Scenario: dude bar usage prints only the sun and the moon
      * > dude bar usage
        """
        🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░
        """

    @roster:barred
    Scenario: dude bar brain sun prints the brain and the sun
      * > dude bar brain sun
        """
        🧠 █████░░░░ 🌞 ░░░░░░░░░
        """

    @roster:barred @roster:barmodels
    Scenario: dude bar models prints only the models
      * > dude bar models
        """
        🎭⁶🐸⁴
        """

    @roster:barred @pomo:paused
    Scenario: dude bar pomo shows a paused pomo
      * > dude bar pomo
        | 🍅 paused |

  Rule: The account shows the login name or its mark

    @roster:barred @roster:barlogin
    Scenario: Dude bar account shows walter for the login walter@example.com, with no mark
      * > dude bar account
        | walter |

    @roster:barlogin
    Scenario: dude bar account on draws the account name
      * > dude bar account on
        | bar is on |
        | account is on |
      * > dude bar account
        | walter |

    @roster:barlogin
    Scenario: dude bar account ICON shows the mark in the bar
      * > dude bar account 🎪
        """
        🎪
        """
      * > dude bar account
        """
        🎪
        """
      * > dude bar account 🐙
        """
        🐙
        """
      * > dude bar account
        """
        🐙
        """

  Rule: A piece off leaves the rest of the bar

    @roster:barred
    Scenario Outline: dude bar <word> off turns the brain off
      * > dude bar <word> off
        | brain is off |
      * > dude bar
        """
        🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░
        """

      Examples:
        | word    |
        | brain   |
        | context |

  Rule: Nothing to show says so

    @roster:barred
    Scenario: A piece with nothing to show says so
      * > dude bar account
        | nothing to show for account |

    @roster:barred @roster:barless
    Scenario: With the bar off and no saved bar it says to put it on
      * > dude bar
        | the bar is off, put it on with: dude bar on |

  Rule: With no input it prints the bar it drew

    @roster:barred @roster:barless
    Scenario: dude bar gets no input from the status line, so it prints the bar it drew
      * > dude bar < ~/status_line.json
        """
        🧠 █████░░░░ 🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░
        """
      * > dude bar < /dev/null
        """
        🧠 █████░░░░ 🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░
        """
