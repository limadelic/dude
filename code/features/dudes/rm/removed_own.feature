Feature: A removed dude stays out while only its own job has its name

  Scenario Outline: A command does not find the removed dude
    * > cd ~/fig
    * > dude dude <command>
      """
      dude is removed, bring it back with: dude dude on
      """

    @roster:ownlive
    Examples: Its own job works
      | command   |
      | off       |
      | hi there  |
      | color red |
      | mv dude5  |

    @roster:ownstop
    Examples: Its own job is stopped
      | command   |
      | off       |
      | hi there  |
      | color red |
      | mv dude5  |
