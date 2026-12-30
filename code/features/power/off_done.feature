@roster:donegone
Feature: Off takes away the row of a done dude, and on brings it back

  Scenario: Off of a done dude takes its color off in its dom
    * > dude dom plum color
      """
      🎳 plum
        wren
      """
    * > dude wren off
      | off: wren |
    * > dude dom plum color

  Scenario: Off of a done dude says off, and a second off says it is off already
    * > dude wren off
      | off: wren |
    * > dude wren off
      | wren is off already |

  Scenario: Off of a done dude keeps it plain in the dudes list
    * > dude wren off
      | off: wren |
    * > dude ls
      """
      🎳 plum
        1  wren
      """

  Scenario: On brings back a done dude that was off
    * > dude wren off
      | off: wren |
    * > dude wren on
      | on: wren |
