@roster:checked
Feature: Dude checks the locals of a set with eli

  Scenario: Eli shows only the silos that fail, under their dom
    * > dude silos eli
      | 🦋 moth |
      | moth.wasp |
      | 🍄 lichen |
      | lichen.fern |
    * > dude silos eli
      | (moth.gnat) |
      | (moth.ant) |
      | (lichen.moss) |
      | (lichen.fern ⑂ frond) |
      | exit 1 |

  Scenario: Each silo that fails has eli's lines under its name
    * > dude silos eli
      | local/nodate has a date |
      | local/keylen key has more than 3 words |
      | exit 1 |

  Scenario: The count says how many silos fail and how many have no local
    * > dude dom lichen eli
      | 1 of 2 fail | 1 has no local |
    * > dude dom lichen eli
      | (lichen.fern ⑂ frond) |
      | exit 1 |

  Scenario: A set where each silo passes shows only the count
    * > dude solos eli
      | 0 of 2 fail | |
    * > dude solos eli
      | (moth.gnat) |
      | (moth.ant) |
      | (no local) |
      | exit 0 |

  Scenario: A filter in front narrows the silos that eli checks
    * > dude dom moth eli
      | 2 of 4 fail | |
    * > dude dom moth eli
      | (lichen.fern) |
      | (lichen) |
      | (lichen.moss) |
      | exit 1 |

  Scenario: A filter with no match shows 0 silos
    * > dude silos *gecko* eli
      | 0 silos |
      | exit 0 |

  Scenario: A fork with a bad local of its own is listed under its full name
    * > dude dom moth eli
      | moth.wasp ⑂ sting | |
