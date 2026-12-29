@roster:barnamed
Feature: dude NAME bar prints the saved bar of that dude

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

  Scenario: dude fox bar says an off dude is off
    * > dude fox bar
      """
      fox is off
      """

  Scenario: dude owl bar says the bar is off with no bar yet
    * > dude owl bar
      """
      the bar is off, put it on with: dude bar on
      """

  Scenario: dude zed bar says no dude is named zed
    * > dude zed bar
      """
      no dude named zed
      """
