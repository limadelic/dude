Feature: Part 1 of the book, one chapter after another

  @roster:reader
  Scenario: Chapter 1, a first dude is made and shows in the list
    * > cd rug
    * > dude yolo
    * > dude new
      | made: dude |
    * > dude ls
      """
        1  dude
      """

  @roster:reader
  Scenario: Chapter 1, a dude goes off and comes back
    * > dude new
      | made: dude |
    * > dude off
      | off: dude |
    * > dude on
      | on: dude |

  @roster:reader
  Scenario: Chapter 1, a dude is made with a name and a color
    * > dude new walter color blue
      | made: walter |
    * > dude walter off
      | off: walter |
    * > dude walter on
      | on: walter |
    * > dude off walter
      | off: walter |

  @roster:reader
  Scenario: Chapter 1, a dude gets another name
    * > dude new walter
      | made: walter |
    * > dude walter mv smokey
      | walter is smokey now |
    * > dude smokey mv walter
      | smokey is walter now |

  @roster:reader
  Scenario: Chapter 1, a removed dude comes back
    * > dude new
      | made: dude |
    * > dude rm
      | removed: dude |
    * > dude -rm
      | back: dude |

  @roster:reader
  Scenario: Chapter 1, a removed dude comes back by name in both orders
    * > dude new walter
      | made: walter |
    * > dude rm walter
      | removed: walter |
    * > dude walter -rm
      | back: walter |
    * > dude walter rm
      | removed: walter |

  @roster:reader
  Scenario: Chapter 2, a new dude has no bar until its next turn
    * > dude new
      | made: dude |
    * > dude bar on
      | bar is on |
    * > dude bar
      | no bar yet for dude, it comes after the next turn |
    * > dude bar brain
      | no bar yet for dude, it comes after the next turn |

  @roster:reader
  Scenario: Chapter 2, the bar goes off and comes back
    * > dude new
      | made: dude |
    * > dude bar off
      | bar is off |
    * > dude bar on
      | bar is on |

  @roster:reader
  Scenario: Chapter 2, the brain of the bar goes off and comes back
    * > dude new
      | made: dude |
    * > dude bar brain off
      | brain is off |
    * > dude bar brain on
      | brain is on |

  @roster:reader
  Scenario: Chapter 2, the usage of the bar goes off and comes back
    * > dude new
      | made: dude |
    * > dude bar usage off
      | usage is off |
    * > dude bar usage on
      | usage is on |

  @roster:reader
  Scenario: Chapter 2, the models of the bar go off and come back
    * > dude new
      | made: dude |
    * > dude bar models off
      | models is off |
    * > dude bar models on
      | models is on |

  @roster:ruler
  Scenario: Chapter 3, the global rules show whole
    * > dude new
      | made: dude |
    * > dude global
      """
      # Core rules

      - run the tests before a commit

      # Shortcuts

      - tldr: say it again in one line
      """

  @roster:ruler
  Scenario: Chapter 3, the global rules show short
    * > dude new
      | made: dude |
    * > dude global short
      """
      # Shortcuts

      1  tldr: say it again in one line
      """

  @roster:ruler
  Scenario: Chapter 3, a dude with no local hears how to start one
    * > dude new
      | made: dude |
    * > dude local
      | no local here or above, start one with: dude set KEY WORDS |

  @roster:ruler
  Scenario: Chapter 3, clean global rules give no fault
    * > dude new
      | made: dude |
    * > dude eli global

  @roster:ruler
  Scenario: Chapter 4, hooks switch on and off
    * > dude new
      | made: dude |
    * > dude hooks on
      | hooks are on |
    * > dude hooks off
      | hooks are off |
