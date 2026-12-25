@roster:handmade
Feature: A session made by hand is a dude in each command

  Background:
    Given the job "7f1a2b60" of session "7f1a2b60-3000-4000-8000-000000003000" has these keys
      | key  | value |
      | name | dude  |

  Scenario: Rm takes out a session made by hand
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b60 |
      | rm 7f1a2b60 |

  Scenario: Rm with the name first takes out a session made by hand
    * > dude dude rm
      | removed: dude |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b60 |
      | rm 7f1a2b60 |

  Scenario: -rm brings a session made by hand back with its session
    * > dude rm dude
      | removed: dude |
    * > dude -rm dude
      | back: dude |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b60 |
      | rm 7f1a2b60 |
      | --bg --name dude --resume 7f1a2b60-3000-4000-8000-000000003000 |
    * > dude ls
      | dude |
      | exit 0 |

  Scenario: Off, off again, then on, for a session made by hand
    * > dude dude off
      | off: dude |
      | exit 0 |
    * > dude dude off
      | dude is off already |
      | exit 0 |
    * > dude dude on
      | on: dude |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b60 |
      | rm 7f1a2b60 |
      | --bg --name dude --resume 7f1a2b60-3000-4000-8000-000000003000 |

  Scenario: Bare off stops only the dude with the default name
    * > dude off
      | off: dude |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b60 |
      | rm 7f1a2b60 |
    * > dude dude.code on
      | dude.code is on already |
      | exit 0 |

  Scenario: Bare on starts only the dude with the default name
    * > dude dude dude.code off
      | off: dude |
      | off: dude.code |
      | exit 0 |
    * > dude on
      | on: dude |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b60 |
      | rm 7f1a2b60 |
      | stop 7f1a2b61 |
      | rm 7f1a2b61 |
      | --bg --name dude --resume 7f1a2b60-3000-4000-8000-000000003000 |
    * > dude dude.code off
      | dude.code is off already |
      | exit 0 |

  Scenario: Mv renames a session made by hand, with no home folder
    * > dude dude mv hello
      | dude is hello now |
      | exit 0 |
    * > dude ls
      | hello |
      | exit 0 |

  Scenario: Mv moves a session made by hand into a dom
    Given the dom "plum" is in the roster
    * > dude dude mv dom plum
      | moved dude |
      | exit 0 |

  Scenario: Color paints a session made by hand
    * > dude dude color green
      | exit 0 |
    * the job "7f1a2b60" has these keys
      | key   | value |
      | color | green |

  Scenario: New of a name that a session made by hand has is refused
    * > dude new dude
      | failed: dude is there already |
      | exit 1 |
    * no claude call was made

  Scenario: The short name finds a session made by hand by its role
    * > dude rm code
      | removed: dude.code |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b61 |
      | rm 7f1a2b61 |

  Scenario: A name that nobody has still says so
    * > dude rm gecko
      | no dude named gecko |
      | exit 1 |
    * no claude call was made
