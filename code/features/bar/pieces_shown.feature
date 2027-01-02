Feature: Pieces shown

  Rule: A piece goes off and on

    @roster:whoami
    Scenario: A piece goes off and on again
      * > dude bar brain off
        | brain is off |
      * > dude bar sort
        | brain off |
      * > dude bar brain on
        | brain is on |

    @roster:whoami
    Scenario: A piece that is off by default can be on
      * > dude bar pomo on
        | pomo is on |
      * > dude bar sort
        | pomo on |

  Rule: Pieces print in the order typed

    @roster:barred
    Scenario: dude bar usage brain prints the usage first and the brain last
      * > dude bar usage brain
        """
        🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░ 🧠 █████░░░░
        """

    @roster:barnamed
    Scenario: dude lark bar brain models prints the brain and the models of lark
      * > dude lark bar brain models
        """
        🧠 █████▓▓▓░ 🎭⁶🐸⁴
        """

    @roster:barnamed
    Scenario: dude lark bar models brain prints the models first and the brain last
      * > dude lark bar models brain
        """
        🎭⁶🐸⁴ 🧠 █████▓▓▓░
        """

    @roster:barnamed
    Scenario: dude lark bar context models prints the brain and the models of lark
      * > dude lark bar context models
        """
        🧠 █████▓▓▓░ 🎭⁶🐸⁴
        """

  Rule: Sort lists the pieces, the named ones first

    @roster:whoami
    Scenario: Sort lists the pieces
      * > dude bar sort
        """
        bar off
        brain on
        pomo off
        sun on
        moon on
        models on
        account off
        """

    @roster:whoami
    Scenario: Sort puts the named pieces first
      * > dude bar sort models usage
        """
        bar off
        models on
        sun on
        moon on
        brain on
        pomo off
        account off
        """

    @roster:whoami
    Scenario: Sort takes the brain by its word
      * > dude bar sort models brain usage
        """
        bar off
        models on
        brain on
        sun on
        moon on
        pomo off
        account off
        """

    @roster:whoami @bar:models_off
    Scenario: Sort keeps a piece that is off
      * > dude bar sort usage
        """
        bar off
        sun on
        moon on
        brain on
        pomo off
        models off
        account off
        """

  Rule: A word that is no piece is named

    @roster:whoami
    Scenario: An unknown piece says so
      * > dude bar nope on
        | no piece named nope, pick from: brain, pomo, sun, moon, models, account |

    @roster:whoami
    Scenario Outline: A word that is no piece is named, for <line>
      * > dude <line>
        """
        no piece named nope, pick from: brain, pomo, sun, moon, models, account
        """

      Examples:
        | line           |
        | bar nope       |
        | bar brain nope |
        | bar sort nope  |

    @roster:barred
    Scenario: dude bar brain star names the word that is no piece with the pick list
      * > dude bar brain star
        """
        no piece named star, pick from: brain, pomo, sun, moon, models, account
        """

    @roster:barred
    Scenario: dude bar brain usage foo names the word that is no piece after pieces
      * > dude bar brain usage foo
        """
        no piece named foo, pick from: brain, pomo, sun, moon, models, account
        """

    @roster:barnamed
    Scenario: dude lark bar brain foo names the word that is no piece after a piece
      * > dude lark bar brain foo
        """
        no piece named foo, pick from: brain, pomo, sun, moon, models, account
        """

  Rule: A line that bar does not know prints the usage

    @roster:whoami
    Scenario: Other words print the usage
      * > dude bar nope on off
        | Usage: dude bar [on\|off\|PIECE...\|PIECE on\|off\|sort [PIECE...]] |
        | pieces: brain pomo sun moon models account |

  Rule: A switch or sort takes no name

    @roster:barnamed
    Scenario Outline: dude lark <words> is refused for a switch or sort
      * > dude lark <words>
        """
        <out> takes no name
        """

      Examples:
        | words         | out           |
        | bar off       | bar off       |
        | bar on        | bar on        |
        | bar sort      | bar sort      |
        | bar brain off | bar brain off |

    @roster:barnamed
    Scenario: A refused name bar off leaves the bar as it was
      * > dude lark bar off
        """
        bar off takes no name
        """
      * > dude lark bar
        """
        🧠 █████▓▓▓░ 🌞 ████░░░░░ 🌛 ██░░░░░░░ 🎭⁶🐸⁴
        """
