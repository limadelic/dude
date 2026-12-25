@roster:empty
Feature: A failed new leaves nothing, even when claude prints no list

  Scenario: A failed new leaves nothing when claude prints no list, and the next try makes the dude
    Given from the home folder
    * the claude fails each job and prints text on agents
    * > dude new robin
      | failed: the job did not start |
      | exit 1 |
    * the folder ".claude/dudes/robin" is not in the home
    * there is no roster row of "robin"
    * there is no roster file in the home
    * the output has no word "ParserError"
    * the claude is good again
    * the claude trusts every folder
    * > dude new robin
      | made: robin |
      | exit 0 |
