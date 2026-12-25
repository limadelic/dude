Feature: A plain name does what the word silo did

  @roster:figforks
  Scenario: A plain name takes a verb the word list does not know
    * > dude otter eli
      | 0 of 1 fail, 1 has no local |
      | exit 0                      |

  @roster:figforks
  Scenario: A plain name takes a new fork
    * > dude otter new fork kit
      | made: otter ⑂ kit |
      | exit 0            |

  @roster:figforks
  Scenario: A plain name takes a set of two names
    * > dude otter reed off
      | otter is off already |
      | reed is off already  |
      | exit 0               |

  @roster:figforks
  Scenario: A plain name after a dom takes only that name
    * > dude dom fig otter off
      | otter is off already |
      | (ibis)               |
      | exit 0               |

  @roster:figforks
  Scenario: A plain name takes a color
    * > dude otter -color
      | 🔴 fig |
      | otter  |
      | exit 0 |

  @roster:figforks
  Scenario: A plain name with a fork takes a verb
    * > dude otter ⑂ feat eli
      | 0 dudes |
      | exit 0  |

  @roster:figforks
  Scenario: A message keeps another dude's name and its spaces
    * > dude otter message "tell reed   hi"
      | exit 0 |
      | message tell reed   hi |

  @roster:figforks
  Scenario: A message keeps a dom in its text
    * > dude otter message "dom fig reed"
      | exit 0 |
      | message dom fig reed |

  @roster:figforks
  Scenario: A new fork takes another dude's name
    * > dude otter new fork reed
      | made: otter ⑂ reed |
      | exit 0 |
