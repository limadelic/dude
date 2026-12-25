@roster:order
Feature: Each command takes the name in both word orders

  Background:
    Given the job "7f1a2b60" of session "7f1a2b60-3000-4000-8000-000000003000" has these keys
      | key  | value |
      | name | dude  |
    And the job "7f1a2b62" of session "7f1a2b62-3000-4000-8000-000000003002" has these keys
      | key  | value |
      | name | walter |
    And the job "7f1a2b63" of session "7f1a2b63-3000-4000-8000-000000003003" has these keys
      | key  | value |
      | name | rm    |
    And the job "7f1a2b64" of session "7f1a2b64-3000-4000-8000-000000003004" has these keys
      | key  | value |
      | name | ls    |

  Scenario Outline: <command> takes <name> in either order
    * > dude <line>
      | <out> |
      | exit <code> |

    Examples:
      | name   | command | line                  | out                   | code |
      | dude   | color   | dude color green      | exit 0                | 0    |
      | dude   | color   | color dude green      | exit 0                | 0    |
      | walter | color   | walter color green    | exit 0                | 0    |
      | walter | color   | color walter green    | exit 0                | 0    |
      | dude   | mv      | dude mv wally         | dude is wally now     | 0    |
      | dude   | mv      | mv dude wally         | dude is wally now     | 0    |
      | walter | mv      | walter mv wally       | walter is wally now   | 0    |
      | walter | mv      | mv walter wally       | walter is wally now   | 0    |
      | dude   | rm      | dude rm               | removed: dude         | 0    |
      | dude   | rm      | rm dude               | removed: dude         | 0    |
      | walter | rm      | walter rm             | removed: walter       | 0    |
      | walter | rm      | rm walter             | removed: walter       | 0    |
      | dude   | off     | dude off              | off: dude             | 0    |
      | dude   | off     | off dude              | off: dude             | 0    |
      | walter | off     | walter off            | off: walter           | 0    |
      | walter | off     | off walter            | off: walter           | 0    |
      | dude   | on      | dude on               | dude is on already    | 0    |
      | dude   | on      | on dude               | dude is on already    | 0    |
      | walter | on      | walter on             | walter is on already  | 0    |
      | walter | on      | on walter             | walter is on already  | 0    |
      | @rm | color | @rm color green | exit 0 | 0 |
      | @rm | color | color @rm green | exit 0 | 0 |
      | @rm | mv | @rm mv wally | rm is wally now | 0 |
      | @rm | mv | mv @rm wally | rm is wally now | 0 |
      | @rm | rm | @rm rm | removed: rm | 0 |
      | @rm | rm | rm @rm | removed: rm | 0 |
      | @rm | off | @rm off | off: rm | 0 |
      | @rm | off | off @rm | off: rm | 0 |
      | @rm | on | @rm on | rm is on already | 0 |
      | @rm | on | on @rm | rm is on already | 0 |
      | @ls | color | @ls color green | exit 0 | 0 |
      | @ls | color | color @ls green | exit 0 | 0 |
      | @ls | mv | @ls mv wally | ls is wally now | 0 |
      | @ls | mv | mv @ls wally | ls is wally now | 0 |
      | @ls | rm | @ls rm | removed: ls | 0 |
      | @ls | rm | rm @ls | removed: ls | 0 |
      | @ls | off | @ls off | off: ls | 0 |
      | @ls | off | off @ls | off: ls | 0 |
      | @ls | on | @ls on | ls is on already | 0 |
      | @ls | on | on @ls | ls is on already | 0 |
      | @walter | color | @walter color green | exit 0 | 0 |
      | @walter | color | color @walter green | exit 0 | 0 |
      | @walter | mv | @walter mv wally | walter is wally now | 0 |
      | @walter | mv | mv @walter wally | walter is wally now | 0 |
      | @walter | rm | @walter rm | removed: walter | 0 |
      | @walter | rm | rm @walter | removed: walter | 0 |
      | @walter | off | @walter off | off: walter | 0 |
      | @walter | off | off @walter | off: walter | 0 |
      | @walter | on | @walter on | walter is on already | 0 |
      | @walter | on | on @walter | walter is on already | 0 |
      | walter | -rm | -rm walter | no dude named walter | 1 |
      | walter | -rm | walter -rm | no dude named walter | 1 |
      | @walter | -rm | -rm @walter | no dude named walter | 1 |
      | @walter | -rm | @walter -rm | no dude named walter | 1 |

  Scenario: -rm with @rm refuses a live rm as it refuses a live walter
    * > dude -rm @rm
      | no dude named rm |
      | exit 1 |
    * the output has the line "no dude named rm"
    * no claude call was made

  Scenario: @rm -rm refuses a live rm as it refuses a live walter
    * > dude @rm -rm
      | no dude named rm |
      | exit 1 |
    * the output has the line "no dude named rm"
    * no claude call was made

  Scenario: -rm with @rm brings back a removed rm
    * > dude rm @rm
      | removed: rm |
    * > dude -rm @rm
      | back: rm |
      | exit 0 |
    * the output has the line "back: rm"

  Scenario: @rm -rm brings back a removed rm
    * > dude rm @rm
      | removed: rm |
    * > dude @rm -rm
      | back: rm |
      | exit 0 |
    * the output has the line "back: rm"
