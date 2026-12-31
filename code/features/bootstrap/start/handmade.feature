@roster:handmade
Feature: The default dude, made by hand

  Scenario: Off with no name stops the default dude
    * > dude off
      | off: dude |
    * > dude dude.code on
      | dude.code is on already |

  Scenario: On with no name starts the default dude
    * > dude off
      | off: dude |
    * > dude dude.code off
      | off: dude.code |
    * > dude on
      | on: dude |
    * > dude dude.code off
      | dude.code is off already |
