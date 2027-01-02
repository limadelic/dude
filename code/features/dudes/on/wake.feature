Feature: Wake

  Rule: A full name, a fork name or a set wakes those dudes

    @roster:named
    Scenario: A full dude name wakes that dude
      * > dude lime.birch on
        | on: lime.birch |

    @roster:named
    Scenario: A fork name as separate words wakes the fork
      * > dude heron ⑂ pear on
        | on: heron ⑂ pear |

    @roster:named
    Scenario: A set with a dude in it wakes the set as before
      * > dude date on
        | on: date |

  Rule: A dude named like a command word takes on and off

    @roster:named
    Scenario: A command word that is also a dude name wakes the dude
      * > dude kiwi on
        | on: kiwi |

    @roster:named
    Scenario Outline: A dude with the name of a command takes on and off
      * > dude <words>
        | <out> |

      Examples:
        | words   | out                |
        | eli on  | on: eli            |
        | @eli on | on: eli            |
        | on eli  | on: eli            |
        | eli off | eli is off already |

  Rule: A parked dude shows off and comes back on

    @roster:switched @off:wick
    Scenario: On resumes a parked dude
      * > dude wick on
        | on: wick |

    @roster:switched @off:wick
    Scenario: A parked dude shows in its view
      * > dude wick
        | ok state: off |
        | bad local: none |

  Rule: On finds a dude by its job, live or off

    @roster:switchjob
    Scenario: A live job under a changed session id is on already
      * > dude heron on
        """
        heron is on already
        """

    @roster:switchjob
    Scenario: A live job found by name only is on already
      * > dude jay ⑂ dusk on
        """
        jay ⑂ dusk is on already
        """

    @roster:switchoff
    Scenario: An off job under a changed session id comes on
      * > dude wren on
        """
        on: wren
        """

  Rule: On after a clear resumes the new session

    @roster:clearoff
    Scenario: On of a dude with no live row resumes the session of its job
      The old session of lark is 7d3e9a10-4000-4000-8000-000000000001, the job state sessionId before the clear.
      The new session of lark is 7d3e9a10-4000-4000-8000-000000000002, the resumeSessionId of the same job state.
      * > dude lark on
        | on: lark |
      * > cat ~/.claude/launches
        | --resume 7d3e9a10-4000-4000-8000-000000000002 |

  Rule: A dude with no dom comes back on

    @roster:nodomstopped
    Scenario: On respawns a stopped dude with no dom
      * > dude finch on
        | on: finch |

    @roster:nodomgone
    Scenario: On resumes a dude with no dom with no off row and no job
      * > dude ls finch
        | finch |
      * > dude finch on
        | on: finch |
      * > dude ls finch
        | finch |

    @roster:nodom
    Scenario: On after off brings back a dude with no dom
      * > dude finch off
        | off: finch |
      * > dude finch on
        | on: finch |

  Rule: On brings back a dude with no job

    @roster:offrow
    Scenario: On brings back a dude whose job folder was taken out
      * > dude dom plum off
        | wren is off already |
      * > dude wren on
        | on: wren |

  Rule: A command word that is no dude is left to its command

    @roster:named
    Scenario: A command word that is no dude leaves the on to that command
      * > dude twins on
        | Usage: dude twins |

  Rule: A role of more than one dude wakes nothing

    @roster:named
    Scenario: One role that is more than one dude wakes nothing
      * > dude maple on
        | more than one dude named maple: |
        | fig.maple                       |
        | pear.maple                      |

  Rule: Two off jobs of one name start nothing

    @roster:switchoff
    Scenario: Two off jobs found by name only start nothing
      * > dude jay ⑂ dusk on
        """
        jay ⑂ dusk has 2 sessions: 7f1a2b2e, 7f1a2b2f
        """
