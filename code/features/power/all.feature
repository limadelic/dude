@roster:allfilter
Feature: All takes every dude on the list, and no removed dude or fork

  Scenario: Rm of every dude takes none out
    * > dude all rm
      """
      rm takes one dude at a time: name one
      """

  Scenario: All off and all on take each dude, and no removed dude or fork
    * > dude all off
      """
      off: otter
      heron is busy, try again when the work is done
      off: wren
      """
    * > dude ls
      """
      🎳 plum
        ~hawk
        heron
        otter
        otter ⑂ kite
        scout
        wren
      """
    * > dude all on
      """
      on: otter
      heron is on already
      on: wren
      """
