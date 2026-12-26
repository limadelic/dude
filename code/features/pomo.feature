@roster:barred
Feature: Pomo

  @pomo:work8
  Scenario: Work session at 8 minutes
    * > dude bar pomo
      | 🍅 ███░░░░░░ |

  @pomo:paused
  Scenario: Paused at lunch
    * > dude bar pomo
      | 🍅 paused |

  @pomo:none
  Scenario: Pomo with no word starts work
    * > dude pomo
      | pomo started: 25 min (work) |
    * > dude bar pomo
      | 🍅 ░░░░░░░░░ |

  @pomo:none
  Scenario: Pomo break starts a break
    * > dude pomo break
      | pomo started: 5 min (break) |
    * > dude bar pomo
      | 🍏 ░░░░░░░░░ |

  @pomo:none
  Scenario: Pomo long break starts a long break
    * > dude pomo long break
      | pomo started: 15 min (long break) |
    * > dude bar pomo
      | 🍏 ░░░░░░░░░ |

  @pomo:none
  Scenario: A second pomo replaces the running one
    * > dude pomo
      | pomo started: 25 min (work) |
    * > dude pomo break
      | pomo started: 5 min (break) |
    * > dude bar pomo
      | 🍏 ░░░░░░░░░ |

  @pomo:none
  Scenario: An unknown word prints usage
    * > dude pomo sideways
      | ERROR: pomo does not know sideways |
      | Usage: dude pomo [work\|break\|long break] |
