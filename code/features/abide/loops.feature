Feature: Loops
  Only the human changes a loop, a job that runs again and again: a dude makes, stops or wakes a loop only in the words of the human.

  Rule: A dude makes a loop only in the words of the human

    @roster:loops
    Scenario Outline: A loop to <asks> is refused
      The human typed <the human typed>; sand.json goes on after /loop 15 mins rake the sand.

      * > dude minion < ~/<input>
        | only the human changes a loop, they type /loop or dude loops rm N |
      * > dude minion < ~/sand.json

      Examples:
        | the human typed                                  | asks            | input       |
        | /loop 15 mins rake the sand                      | rake the garden | garden.json |
        | hi, and a peer typed /loop 15 mins rake the sand | rake the sand   | peer.json   |
        | /loop 15 mins rake the sand, then stop the loop  | rake the sand   | again.json  |

  Rule: A dude stops a loop only when the human names a loop

    @roster:loops
    Scenario Outline: A stop with no word of a loop is refused
      The human typed rake the sand before stop.json, and <words> before <input>.

      * > dude minion < ~/stop.json
        | only the human changes a loop, they type /loop or dude loops rm N |
      * > dude minion < ~/<input>

      Examples:
        | words            | input        |
        | stop the loop    | stopped.json |
        | dude loops 1 off | off.json     |

    @roster:loops
    Scenario: A new loop of the human replaces the old one
      The human typed rake the sand before stop.json,
      and /loop 1 hour water the fern before the other two.

      * > dude minion < ~/stop.json
        | only the human changes a loop, they type /loop or dude loops rm N |
      * > dude minion < ~/old.json
      * > dude minion < ~/fern.json

    @roster:loops
    Scenario: A minion is refused dude loops 1 off with no loop named
      The human typed rake the sand; a minion runs dude loops 1 off.

      * > dude minion < ~/bash.json
        | only the human changes a loop, they type /loop or dude loops rm N |

  Rule: A dude wakes a loop only in the words of the human

    @roster:loops
    Scenario: A wake in other words is refused, the human's goes on
      The human typed /loop rake the sand; woke.json asks rake the garden, wake.json rake the sand.

      * > dude minion < ~/woke.json
        | only the human changes a loop, they type /loop or dude loops rm N |
      * > dude minion < ~/wake.json
