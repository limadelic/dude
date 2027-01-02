Feature: Loops
  Only the human changes a loop, a job that runs again and again: a dude makes, stops or wakes a loop only in the words of the human.

  Rule: A dude makes a loop only in the words of the human

    @roster:loops
    Scenario Outline: A loop is refused when <case>
      * > dude minion < ~/<input>
        | only the human changes a loop, they type /loop or dude loops rm N |
      * > dude minion < ~/sand.json

      Examples:
        | case                                   | input       |
        | its words are not those of the human   | garden.json |
        | its words come only from a peer        | peer.json   |
        | the human said stop the loop after it  | again.json  |

  Rule: A dude stops a loop only when the human names a loop

    @roster:loops
    Scenario Outline: A stop with no word of a loop is refused
      * > dude minion < ~/stop.json
        | only the human changes a loop, they type /loop or dude loops rm N |
      * > dude minion < ~/<input>

      Examples:
        | words            | input        |
        | stop the loop    | stopped.json |
        | dude loops 1 off | off.json     |

    @roster:loops
    Scenario: A new loop of the human replaces the old one
      * > dude minion < ~/stop.json
        | only the human changes a loop, they type /loop or dude loops rm N |
      * > dude minion < ~/old.json
      * > dude minion < ~/fern.json

    @roster:loops
    Scenario: A minion is refused dude loops 1 off with no loop named
      * > dude minion < ~/bash.json
        | only the human changes a loop, they type /loop or dude loops rm N |

  Rule: A dude wakes a loop only in the words of the human

    @roster:loops
    Scenario: A wake in other words is refused, the human's goes on
      * > dude minion < ~/woke.json
        | only the human changes a loop, they type /loop or dude loops rm N |
      * > dude minion < ~/wake.json
