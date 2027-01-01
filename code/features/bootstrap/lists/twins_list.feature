Feature: Twins lists the sessions that share a name and the strays

  @roster:doubled
  Scenario: Twins lists the sessions 4901 and 4902 named plum.finch, and the stray fig.lark, a session in a folder that is no dom
    * > dude twins
      | plum.finch |
      | 4901 |
      | 4902 |
      | fig.lark |

  @roster:doubled @claude:none
  Scenario: With no claude on the path it says so
    * > dude twins
      | claude is not on PATH, install it from https://code.claude.com and open a new terminal |
