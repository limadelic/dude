@roster:looped
Feature: Loops
  A loop makes a dude do its work again and again.
  Loops lists the looped dudes, and loops rm takes a loop out.

  Rule: Loops list the looped dudes, one line each

    Scenario: The loops list the looped dudes
      * > dude loops
        """
        1  dune.sage  At 9:00 AM       sweep the dunes
        2  reef.kelp  Every 5 minutes  check the tide
        """

    Scenario: Ls loops lists the same loops
      * > dude ls loops
        """
        1  dune.sage  At 9:00 AM       sweep the dunes
        2  reef.kelp  Every 5 minutes  check the tide
        """

    @roster:loopedlong
    Scenario: A long loop is one line with the time in plain words
      * > dude loops
        """
        1  reef.tide  Every 10 minutes  watch the moon
        """

    @roster:loopedlong @jobs:stateless
    Scenario: A job folder with no state is not listed
      * > ls ~/.claude/jobs/7c4a2e08-0081-4000-8000-000000000081
        | parent-transcript.jsonl |
      * > cd ~/.claude/jobs/7c4a2e08-0081-4000-8000-000000000081
      * > jq -r '.attachment.tasks[].prompt' parent-transcript.jsonl
        """
        count the crabs
        """
      * > dude loops
        """
        1  reef.tide  Every 10 minutes  watch the moon
        """

    @roster:loopedown
    Scenario: A loop that a dude made in its own session is listed
      * > dude loops
        """
        1  reef.kelp  Every 5 minutes  check the tide
        """

  Rule: A dom or a name lists only its loops

    Scenario: A dom lists its own loops
      * > dude dom reef loops
        """
        1  reef.kelp  Every 5 minutes  check the tide
        """

    Scenario Outline: A name lists the loops of that dude, for <line>
      * > dude <line>
        """
        1  dune.sage  At 9:00 AM  sweep the dunes
        """

      Examples:
        | line            |
        | dune.sage loops |
        | loops dune.sage |

  Rule: After a clear only the new session's loop is listed

    @roster:loopedclear
    Scenario: After a clear the old session's loop is left out, only the new session's loop is listed
      * > dude loops
        """
        1  reef.kelp  At 9:00 AM  count the crabs
        """

  Rule: A loop that the parent of a fork deleted is not listed

    @roster:loopedfork
    Scenario: A loop that the parent of a fork deleted is not listed
      The parent session of reef.dory made the loop watch the school and the loop count the shells, then deleted watch the school.
      * > dude loops
        """
        1  reef.dory  At 9:00 AM  count the shells
        """

    @roster:forkkelp
    Scenario: The parent of reef.kelp deleted a loop, the other stays
      The parent of reef.kelp made check the tide and count the crabs, then deleted check the tide.
      * > cd ~/.claude/projects/reef
      * > jq -r '.message.content[].name' 7c4a2e07-0072-4000-8000-000000000072.jsonl
        | CronDelete |
      * > jq -r '.message.content[].input.id' 7c4a2e07-0072-4000-8000-000000000072.jsonl
        | t0001 |
      * > dude loops
        """
        1  reef.kelp  At 9:00 AM  count the crabs
        """

  Rule: Loops rm and off name each loop they remove

    Scenario: Loops rm names each loop it removes
      * > dude loops rm 1 2
        """
        “remove At 9:00 AM sweep the dunes” → sent to dune.sage
        “remove Every 5 minutes check the tide” → sent to reef.kelp
        """

    Scenario: Loops off names each loop it removes
      * > dude loops off
        """
        “remove At 9:00 AM sweep the dunes” → sent to dune.sage
        “remove Every 5 minutes check the tide” → sent to reef.kelp
        """

    @roster:loopedmulti
    Scenario: Loops rm names a loop of many lines by its first line
      * > dude loops rm 1
        """
        “remove Every 10 minutes Check the rolls” → sent to donny
        """

  Rule: With no permission prompts, a dude holds the remove for a yes

    @roster:loopedmulti @claude:held @jobs:donny_yolo
    Scenario: A loop remove waits for a yes when the dude has no permission prompts
      * > dude loops rm 1
        """
        “remove Every 10 minutes Check the rolls” → held by donny
        """

  Rule: Words after loops go only to the looped dudes

    Scenario: Free words after loops go to each looped dude
      * > dude loops please stop now
        """
        “please stop now” → sent to reef.kelp
        “please stop now” → sent to dune.sage
        """

    Scenario: Words after loops go to a dude with a loop
      * > dude reef.kelp loops please stop now
        """
        “please stop now” → sent to reef.kelp
        """

    Scenario: Words after loops skip a dude with no loop
      * > dude reef.tide loops please stop now
        """
        0 dudes
        """

  Rule: A wrong word after loops is refused

    Scenario Outline: A wrong word after loops is refused, for <line>
      * > dude <line>
        """
        <out>
        """

      Examples:
        | line          | out                  |
        | loops nobody  | no dude named nobody |
        | loops rm nope | no loop nope         |
        | loops rm 9    | no loop 9            |
        | loops stopp   | no dude named stopp  |
