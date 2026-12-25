@roster:switched
Feature: Off and rm keep the color, label, originCwd and order of a job

  Scenario: Off then on keeps color, label, originCwd and order
    Given the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | color | green |
      | cwd | /made/label  🎳 |
      | originCwd | /made/origin  🎳 |
      | order | 6 |
    * > dude silo otter off
      | off: otter |
      | exit 0 |
    * > dude silo otter on
      | on: otter |
      | exit 0 |
    * the job "1a2b3c4d" has these keys
      | key | value |
      | color | green |
      | cwd | /made/label  🎳 |
      | originCwd | /made/origin  🎳 |
      | order | 6 |

  Scenario: Rm then -rm keeps color, label, originCwd and order
    Given the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | color | green |
      | cwd | /made/label  🎳 |
      | originCwd | /made/origin  🎳 |
      | order | 6 |
    * > dude silo otter rm
    * > dude silo otter -rm
      | back: otter |
      | exit 0 |
    * the job "1a2b3c4d" has these keys
      | key | value |
      | color | green |
      | cwd | /made/label  🎳 |
      | originCwd | /made/origin  🎳 |
      | order | 6 |

  Scenario: A job with no color and no order file gets none back
    Given the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | cwd | /made/label  🎳 |
    * > dude silo otter off
      | off: otter |
      | exit 0 |
    * > dude silo otter on
      | on: otter |
      | exit 0 |
    * the job "1a2b3c4d" has these keys
      | key | value |
      | color | none |
      | cwd | /made/label  🎳 |
      | order | none |

  Scenario: An old off row with no such keys still wakes
    Given the claude trusts every folder
    And the parked silo "wick" is in off.json with id "7f1a2b30-2000-4000-8000-000000002030"
    * > dude silo wick on
      | on: wick |
      | exit 0 |
    * these claude calls were made
      | --bg --name wick --resume 7f1a2b30-2000-4000-8000-000000002030 |
    * the job "1a2b3c4d" has these keys
      | key | value |
      | color | none |
      | order | none |
