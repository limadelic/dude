Feature: Rm
  Rm takes a dude out and shows it as removed.
  Ls rm N takes out the dude with that number.

  Rule: Rm shows the dude as removed, and -rm brings it back

    @roster:retired
    Scenario: Rm shows the dude as removed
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

  Rule: A dude with no dom goes and comes back

    @roster:nodom
    Scenario: Rm takes out a dude with no dom, and ls says the way back
      * > dude finch rm
        | removed: finch |
      * > dude ls finch
        | finch is removed, bring it back with: dude finch on |

    @roster:nodom
    Scenario: -rm brings a dude with no dom back
      * > dude finch rm
        | removed: finch |
      * > dude finch -rm
        | back: finch |

  Rule: Rm leaves the other dudes as they are

    @roster:empty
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

  Rule: Rm moves the home of its dude away, and -rm brings it back

    @roster:ownhome
    Scenario: The home of the dude goes away and comes back with dude -rm
      * > dude otter rm
        | removed: otter |
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
        | No such file or directory |
      * > dude -rm otter
        | back: otter |
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
        | otter notes |

    @roster:ownhome
    Scenario: The list shows the dude, ls rm takes its home away and dude -rm brings it back
      * > dude ls
        | 1  otter |
      * > dude ls rm 1
        | removed: otter |
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
        | No such file or directory |
      * > dude -rm otter
        | back: otter |
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
        | otter notes |

  Rule: Rm moves the tmp files out, and -rm gives them back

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

  Rule: Rm leaves a home in place when it is not the dude's own

    @roster:ownhome
    Scenario: A home that git tracks stays where it is
      * > git -C ~/fig/.claude/dudes/otter init -q
      * > git -C ~/fig/.claude/dudes/otter add CLAUDE.md
      * > dude otter rm
        | removed: otter |
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
        | otter notes |

    @roster:ownshared
    Scenario: A home that another dude shares stays where it is
      * > dude otter rm
        | removed: otter |
      * > cat ~/fig/.claude/dudes/otter/CLAUDE.md
        | otter notes |

    @roster:ownforeign
    Scenario: A home that the dude did not make stays where it is
      * > dude otter rm
        | removed: otter |
      * > cat ~/fig/.claude/silos/otter/CLAUDE.md
        | otter notes |

  Rule: Rm of a removed dude takes it off the list

    @roster:homeless
    Scenario: Rm takes the removed walter out of ls, and ls says the way back
      * > dude ls walter
        | 0 dudes |
      * > dude walter rm
        | removed: walter |
      * > dude ls walter
        | walter is removed, bring it back with: dude walter on |
      * > ls ~/lane/.claude/dudes/walter
        | notes.md |

    @roster:crowded
    Scenario: Rm takes a removed dude of a dom out of the dom
      * > dude dom fig
        | finch |
      * > dude heron rm
        | removed: heron |
      * > dude dom fig
        """
        🔴 fig
          fig.oak
          ~finch
          otter
          otter ⑂ dew
          reed
        """

    @roster:strikefork
    Scenario: Rm takes a removed dude and its removed fork out of ls
      * > dude ls
        | 1  reed |
      * > dude walter rm
        | removed: walter |
      * > dude ls
        """
          ~1  reed
        """
      * > dude walter off
        """
        walter is removed, bring it back with: dude walter on
        """

    @roster:retired
    Scenario: A second rm says how to bring the dude back
      * > dude otter rm
        | removed: otter |
      * > dude otter rm
        | otter is removed, bring it back with: dude otter on |
      * > dude ls otter
        | otter is removed, bring it back with: dude otter on |

  Rule: A second rm of a dude that rm took out says the way back

    @roster:homeless
    Scenario: A second rm of the last dude says how to bring it back
      * > dude walter rm
        | removed: walter |
      * > dude walter rm
        | walter is removed, bring it back with: dude walter on |

  Rule: A removed dude with no job shows nothing

    @roster:removedlive
    Scenario: Two removed dudes of one name are not in ls
      * > dude rm dude
        """
        dude is dude1 now
        removed: dude
        """
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """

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

  Rule: Ls rm N removes the dude with that number

    @roster:rmnumber
    Scenario: Ls rm 1 takes out plum and no other dude
      * > dude ls rm 1
        """
        removed: plum
        """
      * > dude ls
        """
        🎳 plum
          1  Maple attic disk full
          2  otter
          3  otter ⑂ feat
        """

    @roster:rmnumber
    Scenario: Ls rm 4 takes out a fork of the list
      * > dude ls rm 4
        """
        removed: otter ⑂ feat
        """
      * > dude ls
        """
        🎳 plum
          1  plum
          2  Maple attic disk full
          3  otter
        """

    @roster:removedlive
    Scenario: Ls rm 1 takes the only dude off the list and no dude is left
      * > dude ls
        """
          1  dude
        """
      * > dude ls rm 1
        """
        off the list: dude
        """
      * > dude ls
        | no dudes yet, start with: dude yolo |

  Rule: Ls rm N takes a session that is no dude off the list, it is not removed

    @roster:rmnumber
    Scenario: Ls rm 2 takes a plain session off the list and it stays off
      * > dude ls
        | 🎳 plum                   |
        | 1  plum                   |
        | 2  Maple attic disk full  |
        | 3  otter                  |
        | 4  otter ⑂ feat           |
      * > dude ls rm 2
        """
        off the list: Maple attic disk full
        """
      * > dude ls
        """
        🎳 plum
          1  plum
          2  otter
          3  otter ⑂ feat
        """

    @roster:rmnumber
    Scenario: Ls rm 2 takes a session with a space off the list
      * > dude ls rm 2
        """
        off the list: Maple attic disk full
        """
      * > dude ls
        """
        🎳 plum
          1  plum
          2  otter
          3  otter ⑂ feat
        """

    @roster:offonly
    Scenario: Ls rm 1 takes a plain session off the list when there is no list of dudes
      * > dude ls
        | 1  Maple attic disk full |
        | 2  crow                  |
      * > dude ls rm 1
        | off the list: Maple attic disk full |
      * > dude ls
        | 1  crow |

  Rule: Ls rm with more numbers takes each off the list

    @roster:rmnumber
    Scenario: Ls rm 1 3 takes out two, the one between stays
      * > dude ls rm 1 3
        """
        removed: plum
        removed: otter
        """
      * > dude ls
        """
        🎳 plum
          1  Maple attic disk full
          2  otter ⑂ feat
        """

    @roster:rmtwin
    Scenario: Ls rm 1 2 takes out both open sessions with one title
      * > dude ls
        | 1  crow |
        | 2  crow |
      * > dude ls rm 1 2
        | off the list: crow |
        | off the list: crow |
      * > dude ls
        | no dudes yet, start with: dude yolo |

  Rule: A number typed two times counts one time

    @roster:rmnumber
    Scenario: Ls rm 2 2 takes one row out, the same number counts one time
      * > dude ls rm 2 2
        | off the list: Maple attic disk full |
      * > dude ls
        | 🎳 plum         |
        | 1  plum         |
        | 2  otter        |
        | 3  otter ⑂ feat |

  Rule: -rm brings back a session that ls rm took off

    @roster:rmnumber
    Scenario: Ls rm 2 then -rm of its name shows the session on the list again
      * > dude ls rm 2
        | off the list: Maple attic disk full |
      * > dude "Maple attic disk full" -rm
        | back: Maple attic disk full |
      * > dude ls
        """
        🎳 plum
          1  plum
          2  Maple attic disk full
          3  otter
          4  otter ⑂ feat
        """

    @roster:rmnumber
    Scenario: After ls rm 2, -rm before the name shows the session again
      * > dude ls rm 2
        | off the list: Maple attic disk full |
      * > dude -rm "Maple attic disk full"
        | back: Maple attic disk full |

    @roster:removedlive
    Scenario: -rm of a name puts the session on the list again
      * > dude ls
        """
          1  dude
        """
      * > dude ls rm 1
        | off the list: dude |
      * > dude -rm dude
        | back: dude |
      * > dude ls
        """
          1  dude
        """

  Rule: A number that is no row takes nothing out

    @roster:rmnumber
    Scenario: Ls rm 2 9 takes nothing out when one number is not a row
      * > dude ls rm 2 9
        | no dude 9 |
      * > dude ls
        | 🎳 plum                   |
        | 1  plum                   |
        | 2  Maple attic disk full  |
        | 3  otter                  |
        | 4  otter ⑂ feat           |

    @roster:rmnumber
    Scenario: Ls rm 9 names no row and takes nothing out
      * > dude ls rm 9
        | no dude 9 |
      * > dude ls otter
        | 🎳 plum |
        | otter   |

    @roster:removedlive
    Scenario: Ls rm 2 on a missing row says no dude 2 and the dude stays
      * > dude ls rm 2
        """
        no dude 2
        """
      * > dude ls
        """
          1  dude
        """

  Rule: A busy dude, or one that does not stop, stays

    @roster:retired
    Scenario: A dude that does not stop fails and stays on the list
      * > dude gull rm
        | gull: Could not stop gull |
      * > dude dom plum
        | gull |
        | heron |

    @roster:busy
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

  Rule: An unknown name fails

    @roster:retired
    Scenario: Rm with an unknown name fails
      * > dude gecko rm
        | no dude named gecko |

  Rule: -rm of a name in no list is refused

    @roster:rmnumber
    Scenario: -rm of a name in no list is refused
      * > dude gecko -rm
        | no dude named gecko |

  Rule: Rm and -rm of a whole list are refused

    @roster:retired
    Scenario Outline: Rm of a whole list is refused and takes nothing out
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

    @roster:retired
    Scenario Outline: Rm with the words in a wrong order shows the usage
      * > dude <words>
        | <output> |
      * > dude ls otter
        """
        🎳 plum
          otter
        """

      Examples:
        | words | output |
        | ls otter rm 1  | Usage: dude FILTERS [COMMAND]              |
        | rm ls 1        | Usage: dude FILTERS [COMMAND]              |

    @roster:retired
    Scenario Outline: -rm of a whole list is refused and brings nothing back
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

    @roster:allfilter
    Scenario: Rm of every dude takes none out
      * > dude all rm
        """
        rm takes one dude at a time: name one
        """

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
