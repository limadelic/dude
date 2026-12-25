Feature: A fork is found by its own name or by its suffix

  @roster:painted
  Scenario: After forks, a name with a star finds the fork by its own name
    * > dude forks t*
      """
      plum
        plum.finch ⑂ tern
      """

  @roster:painted
  Scenario: After forks, a minus and a star take the fork out by its own name
    * > dude forks -t*
      """
      fig
        fig.finch ⑂ egret
      plum
        ~plum.wren ⑂ moth
      """

  @roster:painted
  Scenario: After forks, a name with a star still finds the whole name
    * > dude forks plum*
      """
      plum
        plum.finch ⑂ tern
        ~plum.wren ⑂ moth
      """

  @roster:painted
  Scenario: Without the word forks, a star does not look at the fork name
    * > dude ls t*
      | 0 dudes |

  @roster:painted
  Scenario Outline: <line> finds the one fork by its suffix
    * > dude <line>
      | <out> |

    Examples:
      | line              | out                              |
      | tern todos        | plum.finch ⑂ tern                |
      | egret todos       | fig.finch ⑂ egret                |
      | tern off          | plum.finch ⑂ tern is off already |
      | tern color purple | plum.finch ⑂ tern                |

  @roster:twintern
  Scenario Outline: <line> names both forks and fails
    * > dude <line>
      | more than one dude named tern: plum.finch ⑂ tern, fig.wren ⑂ tern |

    Examples:
      | line              |
      | tern off          |
      | tern todos        |
      | tern color purple |

  @roster:finches
  Scenario: A dom with fork and a name that is no fork fails
    * > dude dom plum fork wren
      | no fork named wren |
    * > dude dom plum
      """
      🎳 plum
        ~plum
        ~plum.finch
        ~otter
      """
