Feature: Off

  Rule: Off of a done dude takes its color off in its dom

    @roster:donegone
    Scenario: Off of a done dude takes its color off in its dom
      * > dude dom plum color
        """
        🎳 plum
          wren
        """
      * > dude wren off
        | off: wren |
      * > dude dom plum color

  Rule: A done dude goes off and on as any dude

    @roster:donegone
    Scenario: Off of a done dude says off, and a second off says it is off already
      * > dude wren off
        | off: wren |
      * > dude wren off
        | wren is off already |

    @roster:donegone
    Scenario: Off of a done dude keeps it plain in the dudes list
      * > dude wren off
        | off: wren |
      * > dude ls
        """
        🎳 plum
          1  wren
        """

    @roster:donegone
    Scenario: On brings back a done dude that was off
      * > dude wren off
        | off: wren |
      * > dude wren on
        | on: wren |

  Rule: Off stops the live job, not the stopped one

    @roster:offlive
    Scenario: Off stops the live job and not the stopped one of the same name
      * > dude fin off
        """
        off: fin
        """
      * > dude fin off
        """
        fin is off already
        """

  Rule: Off takes the job folder of a gone dude out

    @roster:offrow
    Scenario: Off by dom takes the job folder out of the jobs folder
      * > dude dom plum off
        | wren is off already |
      * > ls ~/.claude/jobs
        | 7e7e7e7f |
      * > ls $DUDE_SCRATCH
        | 7e7e7e7e.job |

    @roster:offrow
    Scenario: Off of an ended fork takes its job folder out
      * > dude fork moss off
        | wren ⑂ moss is off already |
      * > ls ~/.claude/jobs
        | 7e7e7e7e |
      * > ls $DUDE_SCRATCH
        | 7e7e7e7f.job |

  Rule: On brings back a dude whose job folder is out

    @roster:offrow
    Scenario: On brings back a dude whose job folder was taken out
      * > dude dom plum off
        | wren is off already |
      * > dude wren on
        | on: wren |

  Rule: Off of a cleared dude parks the session that resumes

    @roster:offrow @roster:clearoff
    Scenario: Off of a cleared dude parks the session that resumes
      The old session of lark is 7d3e9a10-4000-4000-8000-000000000001, the job state sessionId before the clear.
      The new session of lark is 7d3e9a10-4000-4000-8000-000000000002, the resumeSessionId of the same job state.
      * > dude lark off
        | lark is off already |
      * > dude lark on
        | on: lark |
      * > cat ~/.claude/launches
        | --resume 7d3e9a10-4000-4000-8000-000000000002 |

  Rule: An off dude with no row shows plain

    @roster:removedlive
    Scenario: An off dude with no row shows plain beside the removed one
      * > dude off dude
        """
        dude is dude1 now
        off: dude
        """
      * > dude ls
        """
          1  dude
        """

    @roster:removedlive @roster:nodomlive
    Scenario: An off dude with no row shows plain and comes back on
      * > dude off wren
        | off: wren |
      * > dude ls
        """
          1  wren
        """
      * > dude wren on
        | on: wren |

  Rule: A removed dude with no row shows nothing

    @roster:removedlive
    Scenario: A removed dude with no row shows nothing beside the other
      * > dude rm dude
        """
        dude is dude1 now
        removed: dude
        """
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """

  Rule: Off and rm move the scratch out, on and -rm give it back

    @roster:switched @jobs:otter_tmp
    Scenario: Off moves the tmp files out, and on gives them back
      * > dude otter off
        | off: otter |
      * > ls $DUDE_SCRATCH/7f1a2b20
        | draft.md |
        | notes.txt |
      * > dude otter on
        | on: otter |
      * > ls ~/.claude/jobs/7f1a2b20/tmp
        | draft.md |
        | notes.txt |

    @roster:switched @jobs:otter_tmp
    Scenario: Rm moves the tmp files out, and -rm gives them back
      * > dude otter rm
        | removed: otter |
      * > ls $DUDE_SCRATCH/7f1a2b20
        | draft.md |
        | notes.txt |
      * > dude otter -rm
        | back: otter |
      * > ls ~/.claude/jobs/7f1a2b20/tmp
        | draft.md |
        | notes.txt |

  Rule: On starts a dude whose scratch is gone

    @roster:switched @jobs:otter_tmp
    Scenario: On starts a dude whose tmp files are gone
      * > dude otter off
        | off: otter |
      * > mv $DUDE_SCRATCH ~/gone
      * > dude otter on
        | on: otter |
