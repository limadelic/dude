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

    Examples:
      | name   | command | line                  | out                   |
      | dude   | color   | dude color green      | dude |
      | dude   | color   | color dude green      | dude |
      | walter | color   | walter color green    | walter |
      | walter | color   | color walter green    | walter |
      | dude   | mv      | dude mv wally         | dude is wally now     |
      | dude   | mv      | mv dude wally         | dude is wally now     |
      | walter | mv      | walter mv wally       | walter is wally now   |
      | walter | mv      | mv walter wally       | walter is wally now   |
      | dude   | rm      | dude rm               | removed: dude         |
      | dude   | rm      | rm dude               | removed: dude         |
      | walter | rm      | walter rm             | removed: walter       |
      | walter | rm      | rm walter             | removed: walter       |
      | dude   | off     | dude off              | off: dude             |
      | dude   | off     | off dude              | off: dude             |
      | walter | off     | walter off            | off: walter           |
      | walter | off     | off walter            | off: walter           |
      | dude   | on      | dude on               | dude is on already    |
      | dude   | on      | on dude               | dude is on already    |
      | walter | on      | walter on             | walter is on already  |
      | walter | on      | on walter             | walter is on already  |
      | @rm | color | @rm color green | rm |
      | @rm | color | color @rm green | rm |
      | @rm | mv | @rm mv wally | rm is wally now |
      | @rm | mv | mv @rm wally | rm is wally now |
      | @rm | rm | @rm rm | removed: rm |
      | @rm | rm | rm @rm | removed: rm |
      | @rm | off | @rm off | off: rm |
      | @rm | off | off @rm | off: rm |
      | @rm | on | @rm on | rm is on already |
      | @rm | on | on @rm | rm is on already |
      | @ls | color | @ls color green | ls |
      | @ls | color | color @ls green | ls |
      | @ls | mv | @ls mv wally | ls is wally now |
      | @ls | mv | mv @ls wally | ls is wally now |
      | @ls | rm | @ls rm | removed: ls |
      | @ls | rm | rm @ls | removed: ls |
      | @ls | off | @ls off | off: ls |
      | @ls | off | off @ls | off: ls |
      | @ls | on | @ls on | ls is on already |
      | @ls | on | on @ls | ls is on already |
      | @walter | color | @walter color green | walter |
      | @walter | color | color @walter green | walter |
      | @walter | mv | @walter mv wally | walter is wally now |
      | @walter | mv | mv @walter wally | walter is wally now |
      | @walter | rm | @walter rm | removed: walter |
      | @walter | rm | rm @walter | removed: walter |
      | @walter | off | @walter off | off: walter |
      | @walter | off | off @walter | off: walter |
      | @walter | on | @walter on | walter is on already |
      | @walter | on | on @walter | walter is on already |
      | walter | -rm | -rm walter | no dude named walter |
      | walter | -rm | walter -rm | no dude named walter |
      | @walter | -rm | -rm @walter | no dude named walter |
      | @walter | -rm | @walter -rm | no dude named walter |

  Scenario: -rm with @rm refuses a live rm as it refuses a live walter
    * > dude -rm @rm
      | no dude named rm |
    * the output has the line "no dude named rm"
    * no claude call was made

  Scenario: @rm -rm refuses a live rm as it refuses a live walter
    * > dude @rm -rm
      | no dude named rm |
    * the output has the line "no dude named rm"
    * no claude call was made

  Scenario: -rm with @rm brings back a removed rm
    * > dude rm @rm
      | removed: rm |
    * > dude -rm @rm
      | back: rm |
    * the output has the line "back: rm"

  Scenario: @rm -rm brings back a removed rm
    * > dude rm @rm
      | removed: rm |
    * > dude @rm -rm
      | back: rm |
    * the output has the line "back: rm"
