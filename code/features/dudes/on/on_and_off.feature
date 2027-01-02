@roster:switched
Feature: On and off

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

  Rule: On brings back a removed dude, as -rm does

    @roster:listed @off:listed
    Scenario: On brings back a removed dude, as -rm does
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """
      * > dude on
        | back: dude |
      * > dude ls
        """
          1  dude
        """

    @roster:listed @off:listed
    Scenario: On by the removed dude's own name brings it back the same way
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """
      * > dude dude on
        | back: dude |
      * > dude ls
        """
          1  dude
        """

  Rule: On turns on the new dude, not its removed twin

    @roster:empty
    Scenario: On turns on the new dude when its removed namesake is in the trash
      * > dude new api
        | made: api |
      * > dude api rm
        | removed: api |
      * > dude new api
        | made: api |
      * > dude api off
        | off: api |
      * > dude api on
        | on: api |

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

  Rule: A busy dude does not stop

    Scenario: Off does not stop a busy dude
      * > dude heron off
        | heron is busy, try again when the work is done |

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

  Rule: On and off refuse everybody

    Scenario Outline: On and off refuse a set that is everybody
      * > dude <words>
        | that means more than one dude: name one |

      Examples:
        | words     |
        | on *      |
        | off *     |
        | on -forks |

  Rule: Ls with on or off prints the usage

    Scenario Outline: Ls only lists
      * > dude <words>
        | Usage: dude FILTERS [COMMAND] |

      Examples:
        | words        |
        | ls on        |
        | off ls       |
        | ls forks off |
