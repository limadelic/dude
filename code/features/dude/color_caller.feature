@roster:whoami
Feature: A color with no set acts on the caller's own color

  Scenario: Color with no name prints the caller's color
    * I am lark ⑂ sprig
    * > dude color
      | green |

  Scenario: A caller with no color key prints default
    * I am dusk
    * > dude color
      | default |

  Scenario: Color with a name sets the caller's color only
    * I am lark ⑂ sprig
    * > dude color red
    * > dude ls color forks
      | lark ⑂ sprig | red |

  Scenario: Color default clears the caller's color only
    * I am lark ⑂ sprig
    * > dude color default
    * > dude ls color forks
      | 0 dudes |
