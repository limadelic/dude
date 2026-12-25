@roster:order
Feature: A name that is no dude, with a command, says so and sends nothing

  Scenario Outline: <line> names no dude
    * > dude <line>
      | <out> |
      | exit <code> |
    * no claude call was made

    Examples:
      | line            | out                  | code |
      | nobody off      | no dude named nobody | 1    |
      | nobody on       | no dude named nobody | 1    |
      | nobody color    | no dude named nobody | 1    |
      | nobody todos    | no dude named nobody | 1    |
      | nobody todo     | no dude named nobody | 1    |
      | nobody riley    | no dude named nobody | 1    |
      | nobody rules    | no dude named nobody | 1    |
      | nobody plans    | no dude named nobody | 1    |
      | nobody cat todos | no dude named nobody | 1   |
      | cat nobody todo | no dude named nobody | 1    |
      | nobody mv       | no dude named nobody | 1    |
      | nobody abide    | no dude named nobody | 1    |
      | off nobody      | no dude named nobody | 1    |
      | on nobody       | no dude named nobody | 1    |
      | color nobody    | no dude named nobody | 1    |
      | todos nobody    | no dude named nobody | 1    |
      | todo nobody     | no dude named nobody | 1    |
      | mv nobody zed   | no dude named nobody | 1    |

  Scenario Outline: <line> keeps its own answer
    * > dude <line>
      | <out> |
      | exit <code> |

    Examples:
      | line                 | out                           | code |
      | help xyz             | Usage: dude FILTERS [COMMAND] | 1    |
      | local riley          | failed: no session            | 1    |
      | nobody "hello there" | Usage: dude FILTERS [COMMAND] | 1    |
