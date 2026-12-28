@roster:twintern
Feature: Two forks with one suffix name both, and nothing runs

  Scenario Outline: <line> names both forks and fails
    * > dude <line>
      | more than one dude named tern: |
      | fig.wren ⑂ tern                |
      | plum.finch ⑂ tern              |

    Examples:
      | line              |
      | tern off          |
      | off tern          |
      | tern todos        |
      | tern color purple |
