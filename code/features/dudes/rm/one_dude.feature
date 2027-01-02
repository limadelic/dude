Feature: One dude

  Rule: Rm shows the dude struck, and -rm brings it back

    @roster:retired
    Scenario: rm shows the dude struck
      * > dude otter rm
        | removed: otter |
      * > dude ls otter
        | otter is removed, bring it back with: dude otter on |
      * > dude dom plum
        """
        🎳 plum
          plum
          gull
          heron
          heron ⑂ dew
          heron ⑂ mist
        """

    @roster:retired
    Scenario: -rm brings the dude back
      * > dude otter rm
        | removed: otter |
      * > dude otter -rm
        | back: otter |
      * > dude dom plum
        """
        🎳 plum
          plum
          gull
          heron
          heron ⑂ dew
          heron ⑂ mist
          otter
        """

    @roster:retired
    Scenario: Ls shows the dude the same before rm and after -rm
      * > dude ls otter
        """
        🎳 plum
          otter
        """
      * > dude otter rm
        | removed: otter |
      * > dude ls otter
        | otter is removed, bring it back with: dude otter on |
      * > dude otter -rm
        | back: otter |
      * > dude ls otter
        """
        🎳 plum
          otter
        """

  Rule: A full name or a fork name takes rm and -rm

    @roster:named
    Scenario: Rm after a full name takes that dude out
      * > dude lime.birch rm
        | removed: lime.birch |
      * > dude dom oak
        """
        🌰 oak
          ~fig.maple
          ~pear.maple
          ~wren.egret
        """

    @roster:named
    Scenario: Rm after a fork name with the fork mark takes the fork out
      * > dude "date ⑂ fig" rm
        | removed: date ⑂ fig |

    @roster:named
    Scenario: -rm after a full name brings that dude back
      * > dude lime.birch rm
        """
        removed: lime.birch
        """
      * > dude lime.birch -rm
        | back: lime.birch |

    @roster:named
    Scenario: -rm after a fork name with the fork mark brings the fork back
      * > dude date fig rm
        """
        removed: date ⑂ fig
        """
      * > dude "date ⑂ fig" -rm
        | back: date ⑂ fig |

  Rule: Rm takes out each dude of a set, the caller last

    @roster:retired
    Scenario: Rm takes out each dude of the set
      * > dude forks rm
        """
        removed: heron ⑂ dew
        removed: heron ⑂ mist
        """
      * > dude dom plum
        """
        🎳 plum
          plum
          gull
          heron
          otter
        """

    @roster:cleared @dude:dew
    Scenario: After a clear the caller is still taken out last
      * > dude dom fig rm
        """
        removed: fig
        removed: wren
        removed: dew
        """

  Rule: Rm after a dom strikes the dom, and -rm brings it back

    @roster:retired
    Scenario: Rm after a dom shows the dudes of that dom struck
      * > dude dom elm rm
        | removed: elm.fern |
      * > dude ls
        | 3  heron     |

    @roster:retired
    Scenario: Rm after a dom shows the dom struck in every list
      * > dude dom elm rm
        | removed: 🌳 elm    |
        | removed: elm      |
        | removed: elm.fern |
      * > dude ls
        | 3  heron     |
      * > dude doms
        """
        🎳 plum 6
        ~🌳 elm  0
        """
      * > dude dom elm
        | unknown dom: elm |

    @roster:retired
    Scenario: -rm on the dom brings its dudes back on
      * > dude dom elm rm
        | removed: 🌳 elm    |
        | removed: elm      |
        | removed: elm.fern |
      * > dude dom elm -rm
        | back: 🌳 elm |
      * > dude ls
        """
        🎳 plum
          1  plum
          2  gull
          3  heron
          4  heron ⑂ dew
          5  heron ⑂ mist
          6  otter
        🌳 elm
          7  elm
          8  elm.fern
        """

  Rule: A dude with no dom goes and comes back

    @roster:nodom
    Scenario: Rm takes a dude with no dom out and shows nothing
      * > dude finch rm
        | removed: finch |
      * > dude ls finch
        """
        no dudes yet, start with: dude yolo
        """

    @roster:nodom
    Scenario: -rm brings a dude with no dom back
      * > dude finch rm
        | removed: finch |
      * > dude finch -rm
        | back: finch |

  Rule: Rm leaves the other dudes as they are

    @roster:retired @roster:empty
    Scenario: Removing one dude leaves the other one on
      * > dude new
        | made: dude |
      * > dude new walter
        | made: walter |
      * > dude rm walter
        | removed: walter |
      * > dude off
        | off: dude |

    @roster:retired
    Scenario: Rm of a dude leaves the neighbour whose name it contains plain
      * > dude elm.fern rm
        | removed: elm.fern |
      * > dude ls
        """
        🎳 plum
          1  plum
          2  gull
          3  heron
          4  heron ⑂ dew
          5  heron ⑂ mist
          6  otter
        🌳 elm
          7  elm
        """

  Rule: -rm takes the last of two removed dudes of one name

    @roster:tworemoved
    Scenario: -rm takes the last removed dude and leaves the other removed
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """
      * > dude -rm dude
        """
        back: dude2
        """
      * > dude ls
        """
          1  dude2
        """
      * > dude dude1 off
        | dude1 is removed, bring it back with: dude dude1 on |

  Rule: A dude whose kept files are gone is forgotten

    @roster:ownhome
    Scenario: A restart that empties the scratch folder forgets the dude
      * > dude new wren
        | made: wren |
      * > dude otter rm
        | removed: otter |
      * > mv $DUDE_SCRATCH/rm $DUDE_SCRATCH/gone
      * > dude -rm otter
        | no dude named otter |
      * > dude new otter
        | made: otter |

  Rule: -rm says so when it can not bring the dude back

    @roster:retired @roster:pipless
    Scenario: -rm of a removed dude with no session says so and keeps it removed
      * > dude pip -rm
        """
        pip has no session to bring back
        """
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """

    @roster:retired @roster:pipless
    Scenario: -rm of a live dude with a removed row says it is on already
      * > dude new pip
        | made: pip |
      * > dude pip -rm
        | pip is on already |

    @roster:retired @roster:pipless
    Scenario: -rm of an off dude with a removed row says it is off
      * > dude new pip
        | made: pip |
      * > dude pip off
        | off: pip |
      * > dude pip -rm
        | pip is off |
      * > dude ls
        | pip |

  Rule: -rm of a dude that does not come up keeps its row

    @roster:retired @claude:stuck
    Scenario: -rm of a dude that does not come up keeps its row
      * > dude otter rm
        | removed: otter |
      * > dude otter -rm
        | otter: not live after 60 s, state no session |
      * > dude ls otter
        """
        🎳 plum
          otter
        """

  Rule: A busy dude, or one that does not stop, stays

    @roster:retired
    Scenario: A dude that does not stop fails and shows as a normal row
      * > dude gull rm
        | gull: Could not stop gull |
      * > dude dom plum
        | gull |
        | heron |

    @roster:retired @roster:busy
    Scenario: Rm does not take out a busy dude
      * > dude heron rm
        | heron is busy, try again when the work is done |
      * > dude dom plum
        """
        🎳 plum
          plum
          gull
          heron
          heron ⑂ dew
          heron ⑂ mist
          otter
        """

  Rule: An unknown name or dom fails

    @roster:retired
    Scenario: Rm with an unknown name fails
      * > dude gecko rm
        | no dude named gecko |

    @roster:retired
    Scenario: A dom that is not in the roster is unknown
      * > dude dom gecko
        | unknown dom: gecko |

  Rule: Rm and -rm refuse everybody

    @roster:retired
    Scenario Outline: Rm refuses a set that is everybody and takes nothing out
      * > dude <words>
        | <output> |
      * > dude ls otter
        """
        🎳 plum
          otter
        """

      Examples:
        | words          | output                                     |
        | ls rm          | that means more than one dude: name one    |
        | rm ls          | that means more than one dude: name one    |
        | * rm           | that means more than one dude: name one    |
        | rm *           | that means more than one dude: name one    |
        | ls -*finch* rm | that means more than one dude: name one    |
        | ls otter rm 1  | Usage: dude FILTERS [COMMAND]              |
        | rm ls 1        | Usage: dude FILTERS [COMMAND]              |

    @roster:retired
    Scenario Outline: Restore refuses a set that is everybody and brings nothing back
      * > dude otter rm
        | removed: otter |
      * > dude <words>
        | that means more than one dude: name one |
      * > dude ls otter
        | otter is removed, bring it back with: dude otter on |

      Examples:
        | words           |
        | -rm ls          |
        | ls -rm          |
        | -rm *           |
        | * -rm           |
        | ls -*otter* -rm |
        | ls -color -rm   |

  Rule: A role of more than one dude changes nothing

    @roster:named
    Scenario: Rm after a role that is more than one dude changes nothing
      * > dude maple rm
        """
        more than one dude named maple: pear.maple, fig.maple
        """
      * > dude dom oak
        """
        🌰 oak
          ~fig.maple
          ~lime.birch
          ~pear.maple
          ~wren.egret
        """

  Rule: Rm with numbers or words that are no name takes no dude

    @roster:named
    Scenario: Rm with numbers does not change
      * > dude rm 1 3
        | rm needs a name |

    @roster:named
    Scenario: Rm with the words the file takes no dude
      * > dude kiwi rm the file
        """
        Usage: dude FILTERS [COMMAND]
        """
      * > dude dom plum
        """
        🎳 plum
          ~date
          ~eli
          ~heron
          ~kiwi
        """
