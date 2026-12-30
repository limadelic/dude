@roster:sorting
Feature: A renamed dude takes its place in the sort

  Scenario: A dude renamed to a later name moves to its sorted place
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
