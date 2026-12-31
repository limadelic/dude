Feature: Twins lists the sessions that share a name and the strays

  @roster:doubled
  Scenario: Twins lists the two sessions called plum.finch, and the stray fig.lark, a session in a folder that is no dom
    * > dude twins
      | "pid": 4901 |
      | "pid": 4902 |
      | fig.lark |

  @roster:doubled @claude:none
  Scenario: With no claude on the path it says so
    * > dude twins
      | claude is not on PATH |
