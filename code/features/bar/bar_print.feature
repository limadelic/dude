@roster:barred
Feature: dude bar prints the bar that a session drew

  Scenario: dude bar prints the saved bar of dude
    * > dude bar
      """
      🧠 █████░░░░ 🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░
      """

  Scenario Outline: dude bar <word> prints only the brain
    * > dude bar <word>
      """
      🧠 █████░░░░
      """

    Examples:
      | word    |
      | brain   |
      | context |

  Scenario: dude bar usage prints only the sun and the moon
    * > dude bar usage
      """
      🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░
      """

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

  Scenario: A piece with nothing to show says so
    * > dude bar account
      | nothing to show for account |

  @roster:barlogin
  Scenario: Dude bar account shows walter for the login walter@example.com, with no mark
    * > dude bar account
      | walter |

  @pomo:paused
  Scenario: dude bar pomo shows a paused pomo
    * > dude bar pomo
      | 🍅 paused |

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

  @roster:barless
  Scenario: With the bar off and no saved bar it says to put it on
    * > dude bar
      | the bar is off, put it on with: dude bar on |

  @roster:barless
  Scenario: dude bar gets no input from the status line, so it prints the bar it drew
    * > dude bar < ~/status_line.json
      """
      🧠 █████░░░░ 🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░
      """
    * > dude bar < /dev/null
      """
      🧠 █████░░░░ 🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░
      """
