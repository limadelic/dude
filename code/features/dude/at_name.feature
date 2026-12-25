@roster:order
Feature: A word with @ is always a dude, never a command or a filter word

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

  Scenario: Rm with @ takes out the dude named rm
    * > dude rm @rm
      | removed: rm |
      | exit 0 |

  Scenario: -rm with @ brings the dude named rm back
    * > dude rm @rm
      | removed: rm |
    * > dude -rm @rm
      | back: rm |
      | exit 0 |

  Scenario: A message with @ inside its text is text
    * > dude @walter ask @kent
      | sent to walter |
      | exit 0 |
    * these silos got a message
      | walter | ask @kent |

  Scenario: A message to a dude with @ gets the words
    * > dude @walter hi there
      | sent to walter |
      | exit 0 |
    * these silos got a message
      | walter | hi there |

  Scenario Outline: A lone @ or @* is not a name and shows the usage
    * > dude <words>
      | Usage: |
      | exit 1 |
    * no claude call was made
    Examples:
      | words   |
      | @       |
      | @*      |
      | off @   |

  Scenario: Mv to a bare command word is refused and renames nothing
    * > dude mv walter rm
      | failed: rm is a command, use @rm |
      | exit 1 |
    * no claude call was made

  Scenario: Mv to @wren renames walter to wren
    * > dude mv walter @wren
      | walter is wren now |
      | exit 0 |

  Scenario: On with @ takes the dude named rm by his name
    * > dude on @rm
      | rm is on already |
      | exit 0 |

  Scenario: A message to @rm gets the words
    * > dude @rm hi there
      | sent to rm |
      | exit 0 |
    * these silos got a message
      | rm | hi there |

  Scenario: A lone @ in quoted message text is text, as a plain word is
    * > dude @walter ask "@ noon"
      | sent to walter |
      | exit 0 |
    * these silos got a message
      | walter | ask @ noon |

  Scenario: A lone @ in the words of a message is text
    * > dude @walter email me @ noon
      | sent to walter |
      | exit 0 |
    * these silos got a message
      | walter | email me @ noon |

  Scenario Outline: A command word with a quoted name never sends a message, for <line>
    * > dude <line>
      | Usage: |
      | exit 1 |
    * no silo got a message
    * no claude call was made

    Examples:
      | line              |
      | rm "@walter now"  |
      | off "@walter x"   |
      | "@walter x" mv    |
      | @walter x mv      |

  Scenario Outline: The @ of a name is taken away in <line>
    * > dude <line>
      | (<gone>) |

    Examples:
      | line              | gone    |
      | silo @walter      | @walter |
      | silo @rm          | @rm     |
      | fork @walter feat | @walter |
      | recap @walter     | @walter |
      | local @walter     | @walter |
      | minion @walter    | @walter |
      | cat @walter       | @walter |

  Scenario Outline: -rm on a live dude is refused the same way with or without @, for <line>
    * > dude <line>
      | <out> |
      | exit 1 |
    * no claude call was made

    Examples:
      | line        | out                    |
      | -rm walter  | no dude named walter   |
      | -rm @walter | no dude named walter   |

  Scenario: A plain command word is never a dude, even when a dude has its name
    * > dude ls rm
      | set too wide |
      | exit 1 |
    * no claude call was made

  Scenario Outline: A bad name in a name place shows the usage, for <line>
    * > dude <line>
      | Usage: |
      | exit 1 |
    * no silo got a message
    * no claude call was made

    Examples:
      | line       |
      | on @@x     |
      | off @-rm   |
      | recap @@x  |
      | silo @-rm  |
      | new @@x    |
      | rm @a b    |
