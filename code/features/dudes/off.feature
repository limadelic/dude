Feature: Off
  Off stops a dude and keeps it in the list, plain, with ~ before its name.
  A done dude has finished its work, and a stopped job has no process that runs.

  @roster:switched
  Rule: Off stops a dude and keeps it in its dom and the list

    Scenario: Off stops the dude, and it stays in its dom
      * > dude otter off
        | off: otter |
      * > dude dom plum
        | otter |
      * > dude otter off
        | otter is off already |

    Scenario: Off keeps the dude plain in the dudes list
      * > dude otter off
        | off: otter |
      * > dude ls otter
        """
        🎳 plum
          otter
        """

  Rule: An off dude shows plain

    @roster:removedlive
    Scenario: An off dude shows plain beside the removed one
      * > dude off dude
        """
        dude is dude1 now
        off: dude
        """
      * > dude ls
        """
          1  dude
        """

    @roster:nodomlive
    Scenario: An off dude shows plain and comes back on
      * > dude off wren
        | off: wren |
      * > dude ls
        """
          1  wren
        """
      * > dude wren on
        | on: wren |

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

  Rule: Off stops the job that runs, not the stopped one

    @roster:offlive
    Scenario: Off stops the job that runs, and not the stopped job of the same name
      * > dude fin off
        """
        off: fin
        """
      * > dude fin off
        """
        fin is off already
        """

  Rule: Off takes out the job folder of a dude that is off already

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

  Rule: Off after a /clear keeps the new session

    @roster:clearoff
    Scenario: Off of an off dude keeps the session that on resumes
      The old session of lark is 7d3e9a10-4000-4000-8000-000000000001, the job state sessionId before the clear.
      The new session of lark is 7d3e9a10-4000-4000-8000-000000000002, the resumeSessionId of the same job state.
      * > dude lark off
        | lark is off already |
      * > dude lark on
        | on: lark |
      * > cat ~/.claude/launches
        | --resume 7d3e9a10-4000-4000-8000-000000000002 |

  Rule: Off moves the tmp files out, and on gives them back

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

  @roster:switched
  Rule: A dude whose session ended is off, not removed

    @roster:diedon
    Scenario: A dude whose session ended stays in the list, not removed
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

  @roster:switched
  Rule: A star of doms stops each dom it matches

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

  @roster:switched
  Rule: A busy dude does not stop

    Scenario: Off does not stop a busy dude
      * > dude heron off
        | heron is busy, try again when the work is done |

  @roster:switched
  Rule: A dude that does not stop leaves the others to stop

    @roster:busy
    Scenario: A busy dude in the first dom does not stop the later doms
      * > dude doms * off
        | heron is busy, try again when the work is done |
        | off: elm |
        | off: elm.fern |

    Scenario: A dude that does not stop fails, and the others stop
      * > dude gull otter off
        """
        gull: Could not stop gull
        off: otter
        """
      * > dude otter off
        | otter is off already |

  @roster:switched
  Rule: An unknown name, no set or no dom match stops nothing

    Scenario: Off with an unknown name fails
      * > dude gecko off
        | no dude named gecko |

    Scenario: Off with no set stops nothing
      * > dude off
        | no dude named dude |
      * > dude otter on
        | otter is on already |

    Scenario: A star that matches no dom says so
      * > dude doms zz* off
        | No dom matches zz*. Type dude doms to see the doms. |
