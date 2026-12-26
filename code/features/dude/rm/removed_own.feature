Feature: A removed dude stays out while only its own job has its name

  @roster:ownlive
  Scenario Outline: Its own job works, and a command does not find the removed dude
    * > cd ~/fig
    * > dude dude <command>
      """
      failed: no dude named dude
      """

    Examples:
      | command   |
      | off       |
      | on        |
      | hi there  |
      | color red |
      | mv dude5  |

  @roster:ownstop
  Scenario Outline: Its own job is stopped, and a command does not find the removed dude
    * > cd ~/fig
    * > dude dude <command>
      """
      failed: no dude named dude
      """

    Examples:
      | command   |
      | off       |
      | on        |
      | hi there  |
      | color red |
      | mv dude5  |
