@roster:painted
Feature: The suffix of a fork finds that fork

  Scenario Outline: <line> finds the one fork by its suffix
    * > dude <line>
      | <out> |

    Examples:
      | line         | out           |
      | tern todos   | plum.finch ⑂ tern |
      | todos tern   | plum.finch ⑂ tern |
      | egret todos  | fig.finch ⑂ egret |
      | tern off     | plum.finch ⑂ tern is off already |
      | off tern     | plum.finch ⑂ tern is off already |
      | tern color purple | plum.finch ⑂ tern |
