@roster:order
Feature: Each command takes the name in both word orders

  Background:
    Given the job "7f1a2b60" of session "7f1a2b60-3000-4000-8000-000000003000" has these keys
      | key  | value |
      | name | dude  |
    And the job "7f1a2b62" of session "7f1a2b62-3000-4000-8000-000000003002" has these keys
      | key  | value |
      | name | walter |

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
