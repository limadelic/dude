@roster:whoami
Feature: A verb with no name acts on the caller's own dude

  Scenario: The todo with no name shows the caller's todo
    * I am lark ⑂ sprig
    * > dude todo
      | lark ⑂ sprig |
      | - water the sprouts |

  Scenario: The name line of a section is in the caller's color
    * I am lark ⑂ sprig
    * > dude todo
      | lark ⑂ sprig | green |

  Scenario: The name line of another dude is in the color of that dude
    * I am heron
    * > dude lark ⑂ sprig todo
      | lark ⑂ sprig | green |

  Scenario: A caller with no color gets a plain name line
    * I am lark ⑂ sprig
    * > dude color default
    * > dude todo
      | lark ⑂ sprig | default |

  Scenario: A caller with no row is told to ask for one
    * I am moth
    * > dude todo
      | No local for moth: ask dude to add your row. |
