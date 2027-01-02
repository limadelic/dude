@roster:barred
Feature: Pomo
  A pomodoro is a set time of work, then a break.
  Dude pomo puts a pomodoro in the bar: work, a break or a long break.

  Rule: Pomo starts work, a break or a long break

    @pomo:none
    Scenario: Pomo with no word starts work
      * > dude pomo
        """
        pomo started: 25 min (work)
        """
      * > dude bar pomo
        """
        🍅 ░░░░░░░░░
        """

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

  Rule: The bar shows the pomo

    @pomo:work8
    Scenario: Work session at 8 minutes
      * > dude bar pomo
        | 🍅 ███░░░░░░ |

    @pomo:paused
    Scenario: A paused pomo shows in the bar
      * > dude bar pomo
        | 🍅 paused |

  Rule: A new pomo replaces the running one

    @pomo:none
    Scenario: A second pomo replaces the running one
      * > dude pomo
        | pomo started: 25 min (work) |
      * > dude pomo break
        | pomo started: 5 min (break) |
      * > dude bar pomo
        | 🍏 ░░░░░░░░░ |

  Rule: -sound and -msg turn off the sound and the message

    @pomo:none
    Scenario: Pomo break with both minus words says so
      * > dude pomo break -sound -msg
        | pomo started: 5 min (break) -sound -msg |

    @pomo:none
    Scenario: Pomo with a minus word and no phase starts work
      * > dude pomo -sound
        | pomo started: 25 min (work) -sound |

    @pomo:none
    Scenario: Pomo with a minus word before the phase
      * > dude pomo -sound break
        | pomo started: 5 min (break) -sound |

    @pomo:none
    Scenario: Pomo with a minus word after a long break
      * > dude pomo long break -msg
        | pomo started: 15 min (long break) -msg |

  Rule: An unknown word prints the usage

    @pomo:none
    Scenario: An unknown word prints usage
      * > dude pomo sideways
        | pomo does not know sideways |
        | Usage: dude pomo [work\|break\|long break] [-sound] [-msg] |

    @pomo:none
    Scenario: An unknown minus word prints usage
      * > dude pomo -gecko
        | pomo does not know -gecko |
        | Usage: dude pomo [work\|break\|long break] [-sound] [-msg] |
