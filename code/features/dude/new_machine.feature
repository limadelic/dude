@roster:empty
Feature: A new user starts on a new machine

  Scenario: A new user makes a dom and a solo, then turns the solo off and on
    * > dude new dom lanes 🎳
      | made: 🎳 lanes |
    * > dude new solo walter dom lanes
      | made: walter |
    * > dude walter off
      | off: walter |
    * > dude walter on
      | on: walter |
    * > dude dom lanes
      | walter |
