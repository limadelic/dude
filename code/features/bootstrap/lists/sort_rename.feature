@roster:sorting
Feature: A renamed dude takes its place in the sort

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
