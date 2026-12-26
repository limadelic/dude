@roster:whoami
Feature: A color with no set acts on the caller's own color

  @dude:sprig
  Scenario: Color with no name prints the caller's color
    * > dude color
      | green |

  @dude:dusk
  Scenario: A caller with no color key prints default
    * > dude color
      | default |

  @dude:sprig
  Scenario: Color with a name sets the caller's color
    * > dude color red
    * > dude color
      | red |

  @dude:sprig
  Scenario: Color default clears the caller's color
    * > dude color default
    * > dude color
      | default |
    * > dude ls color forks
      | 0 dudes |
