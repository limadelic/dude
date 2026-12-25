@roster:switched
Feature: Off and rm keep the color, label, originCwd and order of a job

  Scenario: Off then on keeps color, label, originCwd and order
    Given the job "7f1a2b20" of session "7f1a2b20-2000-4000-8000-000000002001" has these keys
      | key | value |
      | color | green |
      | cwd | /made/label  🎳 |
      | originCwd | /made/origin  🎳 |
      | order | 6 |
    * > dude otter off
      | off: otter |
    * > dude otter on
      | on: otter |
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
    * > dude otter rm
    * > dude otter -rm
      | back: otter |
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
    * > dude otter off
      | off: otter |
    * > dude otter on
      | on: otter |
    * the job "1a2b3c4d" has these keys
      | key | value |
      | color | none |
      | cwd | /made/label  🎳 |
      | order | none |
