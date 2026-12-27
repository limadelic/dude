@roster:byname @dude:wren
Feature: New makes a dude in the dom of its caller

  Scenario Outline: A new dude goes in the dom of its caller
    * > dude <sentence>
      | made: robin |
    * > dude dom elm
      | robin |

    Examples:
      | sentence               |
      | new robin              |
      | new solo robin dom elm |

  Scenario Outline: A dom given in the sentence sets the dom of the dude
    * > dude <sentence>
      | made: robin |
    * > dude dom fig
      | robin |

    Examples:
      | sentence          |
      | dom fig new robin |
      | new robin dom fig |

  Scenario Outline: A taken name fails and makes nothing
    * > dude new <name>
      | failed: <name> is there already |

    Examples:
      | name  |
      | otter |
      | swift |

  Scenario Outline: A word that is not a name shows the usage
    * > dude new <word>
      | Usage: dude FILTERS [COMMAND] |

    Examples:
      | word   |
      | solo   |
      | rob-in |
      | robin* |

  Scenario Outline: A command word is refused with the @ form
    * > dude new <word>
      | failed: <word> is a command, use @<word> |

    Examples:
      | word |
      | core |
      | idol |
      | don  |
      | off  |

  Scenario: The default dude takes the next free number
    * > dude new
      | made: dude |
    * > dude new
      | made: dude1 |
    * > dude new
      | made: dude2 |

  Scenario: A dude that is off keeps its name
    * > dude new
      | made: dude |
    * > dude dude off
      | off: dude |
    * > dude new
      | made: dude1 |

  Scenario: A taken name in other letters fails with the name of the roster
    * > dude new OTTER
      | failed: otter is there already |

  Scenario: A default dude name that is taken fails
    * > dude new
      | made: dude |
    * > dude new dude
      | failed: dude is there already |

  Scenario Outline: A color in the same sentence still makes the dude
    * > dude <sentence>
      | made: robin |
    * > dude dom elm
      """
      elm
        ~gull
        robin
        swift
        wren
      """

    Examples:
      | sentence                       |
      | new robin color orange         |
      | new robin color orange dom elm |

  Scenario: New with a color alone makes the default dude
    * > dude new color blue
      | made: dude |
    * > dude dom elm
      """
      elm
        dude
        ~gull
        swift
        wren
      """

  Scenario: A removed dude comes back as a new dude
    * > dude new solo gull dom elm
      | made: gull |

  Scenario: A new dude with a dom and a color has both
    * > dude new robin dom elm color orange
      | made: robin |
    * > dude dom elm
      | robin |
    * > cat ~/.claude/jobs/*/state.json
      | "color":"orange" |
      | "cwd":"~/elm" |
    * > ls ~/elm/.claude/dudes
      | robin |
    * > ls ~/.claude/jobs/*
      | order |
