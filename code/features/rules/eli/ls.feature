@roster:checked
Feature: Eli ls
  Eli is the check of the rules: it finds each fault in a local or in the global.
  Ls eli runs eli on each dude of the list and prints the faults of each local; it lists no files.

  Rule: Ls eli prints each fault of each local

    Scenario: Ls eli checks the local of each dude
      * > dude ls eli
        | 🦋 moth                                          |
        | ~moth.wasp                                        |
        | CLAUDE.local.md:2 local/nodate has a date         |
        | moth.wasp ⑂ sting                                 |
        | CLAUDE.local.sting.md:1 local/shape a fork        |
        | CLAUDE.local.sting.md:2 local/keylen key has more |
        | 🍄 lichen                                         |
        | ~lichen.fern                                      |
        | CLAUDE.local.md:2 local/keylen key has more       |
        | 3 of 6 fail, 1 has no local                       |

  Rule: Eli shows only the dudes that fail, under their dom

    Scenario: Eli shows only the dudes that fail, under their dom
      * > dude ls eli
        | 🦋 moth |
        | moth.wasp |
        | moth.wasp ⑂ sting |
        | 🍄 lichen |
        | lichen.fern |

    Scenario: Each dude that fails has eli's lines under its name
      * > dude ls eli
        | local/nodate has a date |
        | local/keylen key has more than 3 words |

  Rule: The count says how many fail and have no local

    Scenario: The count says how many dudes fail and how many have no local
      * > dude dom lichen eli
        | 1 of 2 fail, 1 has no local |

    Scenario: A set where each dude passes shows only the count
      * > dude solos eli
        | 0 of 2 fail |

  Rule: A filter narrows the dudes

    Scenario: A filter in front narrows the dudes that eli checks
      * > dude dom moth eli
        | 2 of 4 fail |

    Scenario: A filter with no match shows 0 dudes
      * > dude ls *gecko* eli
        | 0 dudes |
