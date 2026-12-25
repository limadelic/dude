@roster:painted
Feature: The suffix of a fork finds that fork

  Scenario Outline: <line> finds the one fork by its suffix
    * > dude <line>
      | <out> |
      | exit <code> |

    Examples:
      | line         | out           | code |
      | tern todos   | plum.finch ⑂ tern | 0 |
      | todos tern   | plum.finch ⑂ tern | 0 |
      | egret todos  | fig.finch ⑂ egret | 0 |
      | tern off     | plum.finch ⑂ tern is off already | 0 |
      | off tern     | plum.finch ⑂ tern is off already | 0 |
      | tern color purple | plum.finch ⑂ tern | 0 |
