Feature: Sort
  The don is the one dude at the head of a dom.
  Sort puts the don first, and each parent before its forks.

  Rule: The don comes first, a parent before its forks

    @roster:ranked
    Scenario: The don comes first, and each parent stands before its forks
      * > dude dom plum
        | plum |
        | plum ⑂ agate |
        | ant |
        | ant ⑂ moss |

    @roster:sorting
    Scenario: The don comes first, then the others by name, capital letters first
      * > dude dom plum
        | heron       |
        | Crow        |
        | Wren        |
        | ant         |
        | finch       |
        | finch ⑂ dew |

  Rule: Capital letters come before small letters

    @roster:ranked
    Scenario: Capitals come before small letters
      * > dude ls
        | plum |
        | plum ⑂ Zinc |
        | plum ⑂ agate |
        | Yew |
        | ant |
      * > dude forks
        | plum ⑂ Zinc |
        | plum ⑂ agate |

  Rule: Sort says which dom it sorted

    @roster:figforks
    Scenario Outline: Sort says which dom it sorted
      * > dude <command>
        | sorted: fig |

      Examples:
        | command      |
        | dom fig sort |
        | sort dom fig |

  Rule: A renamed dude moves to its sorted place

    @roster:sorting
    Scenario: A dude renamed to a later name moves to its sorted place
      The job folder 7f1a2b3c-2003-4000-8000-000000002003 is ant, and the job folder 7f1a2b3c-2004-4000-8000-000000002004 is finch.
      The file order of a job is its place in the sort of its dom: 1 is the first, and it is 1 for ant and 3 for finch before the rename.
      After ant is renamed to zed, ant has order 6 and finch has order 4.
      * > dude ant mv zed
        """
        ant is zed now
        """
      * > cat ~/.claude/jobs/7f1a2b3c-2003-4000-8000-000000002003/order
        """
        6
        """
      * > cat ~/.claude/jobs/7f1a2b3c-2004-4000-8000-000000002004/order
        """
        4
        """

  Rule: Sort with an unknown dom or no set is refused

    @roster:sorting
    Scenario: Sort with an unknown dom fails
      * > dude dom gecko sort
        | unknown dom: gecko |

    @roster:sorting
    Scenario: Sort with no set gives the usage
      * > dude sort
        | Usage: |
