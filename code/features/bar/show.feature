Feature: Bar show
  Dude bar prints the bar that the session drew last, or only the pieces that you name.
  The brain shows the context of the session, the sun and the moon show the usage, and the account shows the login.

  Rule: Dude bar prints the bar the session drew

    @roster:barred
    Scenario: dude bar prints the saved bar of dude
      * > dude bar
        """
        🧠 █████░░░░ 🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░
        """

    @roster:barless
    Scenario: dude bar typed in a shell prints the bar that it drew last
      * > dude bar < ~/status_line.json
        """
        🧠 █████░░░░ 🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░
        """
      * > dude bar < /dev/null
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

    @roster:barmodels
    Scenario: dude bar models prints only the models
      * > dude bar models
        """
        🎭⁶🐸⁴
        """

  Rule: The account shows the login name or an icon that you set

    @roster:barlogin
    Scenario: Dude bar account shows the login name, with no mark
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

  @roster:barnamed
  Rule: A name shows its brain, and the sun and moon of the caller

    Scenario Outline: dude <line> prints the brain of lark and the sun and moon of the caller
      * > dude <line>
        """
        🧠 █████▓▓▓░ 🌞 ████░░░░░ 🌛 ██░░░░░░░ 🎭⁶🐸⁴
        """

      Examples:
        | line     |
        | lark bar |
        | bar lark |

    Scenario Outline: dude <line> prints the brain of the fork and the sun and moon of the caller
      * > dude <line>
        """
        🧠 ███░░░░░░ 🌞 ████░░░░░ 🌛 ██░░░░░░░
        """

      Examples:
        | line             |
        | lark ⑂ sprig bar |
        | bar lark ⑂ sprig |

  Rule: A piece off leaves the rest of the bar

    @roster:barred
    Scenario Outline: dude bar <word> off turns the brain off
      * > dude bar <word> off
        | brain is off |
      * > jq . ~/.claude/dude/bar.json
        """
        {
          "pieces": {
            "context": false
          }
        }
        """
      * > dude bar
        """
        🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░
        """

      Examples:
        | word    |
        | brain   |
        | context |

  @roster:barnamed
  Rule: A dude with no bar says so

    Scenario: Bar of an off dude says that it is off
      * > dude fox bar
        """
        fox is off
        """

    Scenario: dude owl bar says the bar is off with no bar yet
      * > dude owl bar
        """
        the bar is off, put it on with: dude bar on
        """

    @roster:walters
    Scenario: A dude with a new name and no bar says the bar is off
      * > dude walter mv sage
        | walter is walter1 now |
        | walter is sage now |
      * > dude sage bar
        """
        the bar is off, put it on with: dude bar on
        """

  Rule: Nothing to show says so

    @roster:barred
    Scenario: A piece with nothing to show says so
      * > dude bar account
        | nothing to show for account |

    @roster:barless
    Scenario: With the bar off and no saved bar it says to put it on
      * > dude bar
        | the bar is off, put it on with: dude bar on |

  @roster:barnamed
  Rule: A name that is no dude says so

    Scenario: dude zed bar says no dude is named zed
      * > dude zed bar
        """
        no dude named zed
        """
