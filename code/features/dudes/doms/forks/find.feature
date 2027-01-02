Feature: Find
  The name after ⑂ finds the fork.

  Rule: The name after ⑂ finds that fork

    @roster:painted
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

  Rule: After forks, a star finds the name after ⑂ too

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
    Scenario: After forks, a name with a star finds the whole name too
      * > dude forks plum*
        """
        plum
          plum.finch ⑂ tern
          ~plum.wren ⑂ moth
        """

    @roster:painted
    Scenario: Without the word forks, a star does not look at the fork name
      * > dude ls t*
        """
        0 dudes
        """

  Rule: Forks with the same name after ⑂ are a group

    @roster:grouped
    Scenario: A suffix lists its forks from all doms, under their dom
      * > dude fork dew
        | 🌳 elm |
        | elm.fern ⑂ dew |
        | 🍂 oak |
        | oak.wren ⑂ dew |

    @roster:grouped
    Scenario: The full name still gives one fork
      * > dude fork elm.fern ⑂ dew
        | 🌳 elm |
        | elm.fern ⑂ dew |

  Rule: A dom and a name find the forks of that dom

    @roster:figforks
    Scenario Outline: A dom and a fork name find the fork in the dom and in the forked dom
      * > dude dom fig <fork>
        """
        🔴 fig
          otter ⑂ feat
        fig ⑂ feat
          reed ⑂ feat
          crow ⑂ feat
        """

      Examples:
        | fork      |
        | fork feat |
        | fork fe*  |

    @roster:figforks
    Scenario: The dom of the fork decides, not the dom of its parent
      * > dude dom plum
        | 🎳 plum |
        | crow    |
      * > dude dom fig fork feat
        | fig ⑂ feat  |
        | crow ⑂ feat |
      * > dude dom plum fork feat
        """
        """

    @roster:grouped
    Scenario: A dom and a suffix list only the forks of that dom
      * > dude dom oak fork dew
        | 🍂 oak |
        | oak.wren ⑂ dew |

  Rule: A dom and a plain name find only that dude

    @roster:figforks
    Scenario: A plain name after a dom takes only that name
      * > dude dom fig otter off
        | otter is off already |

  Rule: A command for one fork fails when two forks have that name after ⑂

    @roster:twintern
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

  Rule: A name that is no fork fails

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

    @roster:grouped
    Scenario: An unknown suffix fails
      * > dude fork gecko
        | no fork named gecko |

  Rule: A ⑂ in the name alone does not make a fork

    @roster:forkprop
    Scenario: Forks lists otter ⑂ feat, a fork
      * > dude forks
        | fig |
        | otter ⑂ feat |
      * > dude fork feat
        | fig |
        | otter ⑂ feat |

    @roster:forkprop
    Scenario: Ls -forks keeps finch ⑂ feat, its name has ⑂ but it is no fork
      * > dude forks
        | fig |
        | otter ⑂ feat |
      * > dude ls -forks
        | fig |
        | otter |
        | finch ⑂ feat |
        | reed |
        | reed ⑂ dew |
