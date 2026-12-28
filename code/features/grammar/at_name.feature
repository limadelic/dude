@roster:order
Feature: A word with @ is always a dude, never a command or a filter word

  Scenario: Rm with @ takes out dude rm
    * > dude rm @rm
      | removed: rm |

  Scenario: -rm with @ brings dude rm back
    * > dude rm @rm
      | removed: rm |
    * > dude -rm @rm
      | back: rm |

  Scenario: A message with @ inside its text is text
    * > dude @walter ask @kent
      | “ask @kent” → sent to walter |

  Scenario: A message with @ gets the words
    * > dude @walter hi there
      | “hi there” → sent to walter |

  Scenario Outline: A lone @ shows the usage
    * > dude <words>
      | Usage: |
    Examples:
      | words |
      | @     |
      | @*    |
      | off @ |

  Scenario: Mv to a command word is refused
    * > dude mv walter rm
      | failed: rm is a command, use @rm |

  Scenario: Mv to @wren renames walter to wren
    * > dude mv walter @wren
      | walter is wren now |

  Scenario: On with @ takes the dude named rm by name
    * > dude on @rm
      | rm is on already |

  Scenario: A lone @ in a quoted message is text
    * > dude @walter ask "@ noon"
      | “ask @ noon” → sent to walter |

  Scenario Outline: A quoted name in a command word shows the usage, for <line>
    * > dude <line>
      | Usage: |

    Examples:
      | line             |
      | rm "@walter now" |
      | off "@walter x"  |
      | "@walter x" mv   |
      | @walter x mv     |

  Scenario Outline: -rm on a live dude is refused, for <line>
    * > dude <line>
      | <out> |

    Examples:
      | line        | out                  |
      | -rm walter  | failed: no dude named walter |
      | -rm @walter | failed: no dude named walter |

  Scenario: A command word is never a dude
    * > dude ls rm
      | failed: that means more than one dude: name one |

  Scenario Outline: A bad name shows the usage, for <line>
    * > dude <line>
      | Usage: |

    Examples:
      | line      |
      | on @@x    |
      | off @-rm  |
      | recap @@x |
      | new @@x   |
      | rm @a b   |
