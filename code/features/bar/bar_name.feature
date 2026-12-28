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

  Scenario: dude owl bar says it has no bar yet
    * > dude owl bar
      """
      no bar yet for owl
      """

  Scenario: dude zed bar says no dude is named zed
    * > dude zed bar
      """
      no dude named zed
      """
