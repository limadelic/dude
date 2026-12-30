Feature: A removed dude stays out while only its own job has its name

  @roster:ownlive
  Scenario Outline: Its own job works, and a command does not find the removed dude
    * > cd ~/fig
    * > dude dude <command>
      """
      dude is removed, bring it back with: dude dude on
      """

    Examples:
      | command   |
      | off       |
      | hi there  |
      | color red |
      | mv dude5  |

  @roster:ownstop
  Scenario Outline: Its own job is stopped, and a command does not find the removed dude
    * > cd ~/fig
    * > dude dude <command>
      """
      dude is removed, bring it back with: dude dude on
      """

    Examples:
      | command   |
      | off       |
      | hi there  |
      | color red |
      | mv dude5  |
