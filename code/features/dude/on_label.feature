@roster:switched
Feature: On keeps the row of a dude under the label of its dom

  Scenario: A dude that was off comes back under the label
    Given the row of "otter" is under the folder "dom/plum  🎳"
    * > dude otter off
    * > dude otter on
      | on: otter |
      | exit 0 |
    * the row of "otter" is under the label "dom/plum  🎳"

  Scenario: A stopped dude wakes under the label
    Given the row of "wren" is under the folder "dom/plum  🎳"
    * > dude wren on
      | on: wren |
      | exit 0 |
    * the row of "wren" is under the label "dom/plum  🎳"

  Scenario: A removed dude comes back under the label
    Given the row of "otter" is under the folder "dom/plum  🎳"
    * > dude otter rm
    * > dude otter -rm
      | back: otter |
      | exit 0 |
    * the row of "otter" is under the label "dom/plum  🎳"
