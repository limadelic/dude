@roster:doubled
Feature: One name twice

  Rule: Twins lists the sessions that share a name and the strays

    Scenario: Twins lists the sessions 4901 and 4902 named plum.finch, and the stray fig.lark, a session in a folder that is no dom
      * > dude twins
        | plum.finch |
        | 4901 |
        | 4902 |
        | fig.lark |

  Rule: With no claude twins says so

    @claude:none
    Scenario: With no claude on the path it says so
      * > dude twins
        | claude is not on PATH, install it from https://code.claude.com and open a new terminal |
