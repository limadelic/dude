@roster:switched
Feature: On and off start and stop dudes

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

  @roster:diedon
  Scenario: On starts a dude that is off
    * > dude wren on
      | on: wren |
    * > dude wren on
      | wren is on already |

  Scenario: On brings back a dude that has no job
    * > dude finch on
      | on: finch |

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

  @roster:forkdoms
  Scenario: Off with a pattern stops each dom that it matches
    * > dude doms fig* off
      """
      off: otter
      off: reed
      off: reed ⑂ feat
      """
    * > dude crow on
      | crow is on already |

  @roster:forkdoms
  Scenario: On with a pattern starts each dom that it matches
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

  @roster:busy
  Scenario: A busy dude in the first dom does not stop the later doms
    * > dude doms * off
      | heron is busy, try again when the work is done |
      | off: elm |
      | off: elm.fern |

  Scenario: A pattern that matches no dom says so
    * > dude doms zz* off
      | No dom matches zz*. Type dude doms to see the doms. |

  Scenario: Off does not stop a busy dude
    * > dude heron off
      | heron is busy, try again when the work is done |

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

  Scenario: A dude that does not stop fails, and the others stop
    * > dude gull otter off
      """
      gull: Could not stop gull
      off: otter
      """
    * > dude otter off
      | otter is off already |

  Scenario: Off with an unknown name fails
    * > dude gecko off
      | no dude named gecko |

  Scenario: Off with no set stops nothing
    * > dude off
      | no dude named dude |
    * > dude otter on
      | otter is on already |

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

  Scenario Outline: On and off refuse a set that is everybody
    * > dude <words>
      | that means more than one dude: name one |

    Examples:
      | words     |
      | on *      |
      | off *     |
      | on -forks |

  Scenario Outline: Ls only lists
    * > dude <words>
      | Usage: dude FILTERS [COMMAND] |

    Examples:
      | words        |
      | ls on        |
      | off ls       |
      | ls forks off |

  @roster:diedon
  Scenario: A dude whose session died with no process comes on
    * > dude wren on
      | on: wren |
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

  @roster:diedon
  Scenario: A message to a dude whose session ended says it is off
    * > dude wren the rug ties the room
      """
      wren is off
      """
