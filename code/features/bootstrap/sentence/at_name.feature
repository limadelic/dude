@roster:order
Feature: A word with @ is always a dude, never a command or a filter word

  Scenario: Rm with @ takes out the dude named rm
    * > dude rm @rm
      | removed: rm |

  Scenario: -rm with @ brings the dude named rm back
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

  Scenario Outline: A bad @ name shows the usage, for <line>
    * > dude <line>
      | Usage: |

    Examples:
      | line         |
      | @            |
      | @*           |
      | off @        |
      | rm "@walter now" |
      | off "@walter x"  |
      | "@walter x" mv   |
      | @walter x mv     |
      | on @@x       |
      | off @-rm     |
      | recap @@x    |
      | new @@x      |
      | rm @a b      |

  Scenario: Mv to a command word is refused
    * > dude mv walter rm
      | rm is a command, use @rm |

  Scenario: Mv to @wren renames walter to wren
    * > dude mv walter @wren
      | walter is wren now |

  Scenario: On with @ takes the dude named rm by name
    * > dude on @rm
      | rm is on already |

  Scenario: A lone @ in a quoted message is text
    * > dude @walter ask "@ noon"
      | “ask @ noon” → sent to walter |

  Scenario Outline: -rm of a name with no dude says no dude named it, for <line>
    * > dude <line>
      | <out> |

    Examples:
      | line        | out                  |
      | -rm walter  | no dude named walter |
      | -rm @walter | no dude named walter |

  Scenario: A command that needs one dude is refused when its words mean more than one
    * > dude ls rm
      | that means more than one dude: name one |

