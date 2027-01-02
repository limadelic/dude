Feature: On
  On starts a dude, or brings it back.

  @roster:switched
  Rule: On starts a dude that is off

    Scenario: On after off wakes the dude again
      * > dude otter off
        | off: otter |
      * > dude otter on
        | on: otter |

    Scenario: On after off keeps the dude in its dom
      * > dude jay off
        | off: jay |
      * > dude jay on
        | on: jay |
      * > dude dom oak
        """
        🌰 oak
          jay
          jay ⑂ mist
          jay ⑂ wick
        """

    @roster:diedon
    Scenario: A dude whose session died with no process comes on
      * > dude wren on
        | on: wren |
      * > dude wren on
        | wren is on already |
      * > dude ls
        """
        🎳 plum
          ~1   finch
          2   gull
          3   heron
          4   otter
          5   tern
          6   wren
        🌳 elm
          7   elm.fern
          8   elm.reed
        🌰 oak
          9   jay
          10  jay ⑂ mist
          11  jay ⑂ wick
        """

  Rule: An off dude shows as off and comes back on

    @roster:switched @off:wick
    Scenario: On resumes an off dude
      * > dude wick on
        | on: wick |

    @roster:switched @off:wick
    Scenario: An off dude shows in its view
      * > dude wick
        | ok state: off |
        | bad local: none |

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
    Scenario: On of a name wakes that dude
      * > dude date on
        | on: date |

  @roster:switched
  Rule: Off and on take each dude of a set

    Scenario: Off and on take each dude of the set
      * > dude dom elm off
        """
        off: elm.fern
        off: elm.reed
        """
      * > dude on dom elm
        """
        on: elm.fern
        on: elm.reed
        """

    Scenario: On after off brings back each dude that the dom shows
      * > dude dom oak off
        """
        off: jay
        off: jay ⑂ mist
        off: jay ⑂ wick
        """
      * > dude dom oak
        """
        🌰 oak
          jay
          jay ⑂ mist
          jay ⑂ wick
        """
      * > dude dom oak on
        """
        on: jay
        on: jay ⑂ mist
        on: jay ⑂ wick
        """

  @roster:switched
  Rule: On of a set skips the dudes that are on

    Scenario: On of forks starts a gone fork and skips a live one
      * > dude forks on
        """
        on: jay ⑂ dusk
        jay ⑂ mist is on already
        jay ⑂ wick is on already
        """

    Scenario: A set of dudes that are on already says so
      * > dude dom oak on
        """
        jay is on already
        jay ⑂ mist is on already
        jay ⑂ wick is on already
        """

  @roster:switched
  Rule: A star of doms stops or starts each dom it matches

    @roster:forkdoms
    Scenario: Off with a star stops each dom that it matches
      * > dude doms fig* off
        """
        off: otter
        off: reed
        off: reed ⑂ feat
        """
      * > dude crow on
        | crow is on already |

    @roster:forkdoms
    Scenario: On with a star starts each dom that it matches
      * > dude doms fig* off
        """
        off: otter
        off: reed
        off: reed ⑂ feat
        """
      * > dude doms fig* on
        """
        on: otter
        on: reed
        on: reed ⑂ feat
        """

  @roster:switched
  Rule: On brings back a dude with no job

    Scenario: On gives finch a new start when Claude has no finch
      * > dude ls
        """
        🎳 plum
          ~1   finch
          2   gull
          3   heron
          4   otter
          5   tern
          6   wren
        🌳 elm
          7   elm.fern
          8   elm.reed
        🌰 oak
          9   jay
          10  jay ⑂ mist
          11  jay ⑂ wick
        """
      * > dude ls finch
        | finch |
      * > dude finch on
        | on: finch |

    @roster:offrow
    Scenario: On brings back a dude whose job folder was taken out
      * > dude dom plum off
        | wren is off already |
      * > dude wren on
        | on: wren |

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
    Scenario: On starts the stopped finch, a dude with no dom
      * > dude ls
        """
          1  finch
        """
      * > dude ls finch
        | finch |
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

  Rule: On starts a dude whose scratch is gone

    @roster:switched @jobs:otter_tmp
    Scenario: On starts a dude whose tmp files are gone
      * > dude otter off
        | off: otter |
      * > mv $DUDE_SCRATCH ~/gone
      * > dude otter on
        | on: otter |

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

  Rule: A command word that is no dude is left to its command

    @roster:named
    Scenario: A command word that is no dude leaves the on to that command
      * > dude twins on
        | Usage: dude twins |

  @roster:switched
  Rule: Ls with on or off prints the usage

    Scenario Outline: Ls only lists
      * > dude <words>
        | Usage: dude FILTERS [COMMAND] |

      Examples:
        | words        |
        | ls on        |
        | off ls       |
        | ls forks off |

  @roster:switched
  Rule: On and off refuse everybody

    Scenario Outline: On and off refuse a set that is everybody
      * > dude <words>
        | that means more than one dude: name one |

      Examples:
        | words     |
        | on *      |
        | off *     |
        | on -forks |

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
