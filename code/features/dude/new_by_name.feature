@roster:byname
Feature: New makes a dude in the dom of its caller

  Scenario Outline: A new dude goes in the dom of its caller
    * I am wren
    * > dude <sentence>
      | made: robin |
    * > dude dom elm
      | robin |
    Examples:
      | sentence               |
      | new robin              |
      | new solo robin dom elm |

  Scenario Outline: A dom given in the sentence sets the dom of the dude
    * I am wren
    * > dude <sentence>
      | made: robin |
    * > dude dom fig
      | robin |
    Examples:
      | sentence          |
      | dom fig new robin |
      | new robin dom fig |

  Scenario Outline: A taken name fails and makes nothing
    * I am wren
    * > dude new <name>
      | failed: <name> is there already |
    Examples:
      | name  |
      | otter |
      | swift |

  Scenario Outline: A word that is not a name shows the usage
    * I am wren
    * > dude new <word>
      | Usage: dude FILTERS [COMMAND] |
    Examples:
      | word   |
      | solo   |
      | rob-in |
      | robin* |

  Scenario Outline: A command word is refused with the @ form
    * I am wren
    * > dude new <word>
      | failed: <word> is a command, use @<word> |
    Examples:
      | word |
      | core |
      | idol |
      | don  |
      | off  |

  Scenario: The default dude takes the next free number
    * I am wren
    * > dude new
      | made: dude |
    * > dude new
      | made: dude1 |
    * > dude new
      | made: dude2 |

  Scenario: A dude that is off keeps its name
    * I am wren
    * > dude new
    * > dude dude off
    * > dude new
      | made: dude1 |

  Scenario: A default dude name that is taken fails
    * I am wren
    * > dude new
    * > dude new dude
      | failed: dude is there already |

  Scenario Outline: A name alone takes a color in the same sentence
    * I am wren
    * > dude <sentence>
    * > dude dom elm
      | robin | orange |
    Examples:
      | sentence                       |
      | new robin color orange         |
      | new robin color orange dom elm |

  Scenario: New with a color alone makes the default dude with the color
    * I am wren
    * > dude new color blue
    * > dude dom elm
      | dude | blue |

  Scenario: A removed dude comes back as a new dude
    * I am wren
    * > dude new solo gull dom elm
      | made: gull |
