@roster:painted
Feature: A removed dom takes its forks out of the lists, and -rm brings them back

  Scenario: The forks of a removed dom are in no list, and come back with the dom
    * > dude dom plum rm
      | exit 0 |
    * > dude forks
      | (plum.finch ⑂ tern) |
      | (plum.wren ⑂ moth) |
    * > dude dom plum -rm
      | exit 0 |
    * > dude forks
      | plum.finch ⑂ tern |
