@roster:named
Feature: Off stops a dude by its name, with no silo word

  Scenario: A full dude name stops that dude
    Given the claude job "7f1a2b46" named "elita.benito" with session "7f1a2b40-2000-4000-8000-000000000006" is live
    * > dude elita.benito off
      | off: elita.benito |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b46 |
      | rm 7f1a2b46 |

  Scenario: A fork name as one quoted argument stops the fork
    Given the claude job "7f1a2b43" named "silo ⑂ local" with session "7f1a2b40-2000-4000-8000-000000000003" is live
    * > dude "silo ⑂ local" off
      | off: silo ⑂ local |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b43 |
      | rm 7f1a2b43 |

  Scenario: A fork name as separate words stops the fork
    Given the claude job "7f1a2b43" named "silo ⑂ local" with session "7f1a2b40-2000-4000-8000-000000000003" is live
    * > dude silo ⑂ local off
      | off: silo ⑂ local |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b43 |
      | rm 7f1a2b43 |

  Scenario: Two words with no fork mark between them name the fork
    Given the claude job "7f1a2b43" named "silo ⑂ local" with session "7f1a2b40-2000-4000-8000-000000000003" is live
    * > dude silo local off
      | off: silo ⑂ local |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b43 |
      | rm 7f1a2b43 |

  Scenario: One word that is the role of one dude stops that dude
    Given the claude job "7f1a2b46" named "elita.benito" with session "7f1a2b40-2000-4000-8000-000000000006" is live
    * > dude benito off
      | off: elita.benito |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b46 |
      | rm 7f1a2b46 |

  Scenario: One role that is more than one dude stops nothing
    * > dude arana off
      | mill.arana quijote.arana |
      | exit 1 |
    * no claude call was made

  Scenario: A name that no dude has fails
    * > dude gecko off
      | no dude named gecko |
      | exit 1 |
    * no claude call was made

  Scenario: Off before the name stops the dude
    Given the claude job "7f1a2b41" named "eli" with session "7f1a2b40-2000-4000-8000-000000000001" is live
    * > dude off eli
      | off: eli |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b41 |
      | rm 7f1a2b41 |

  Scenario: A set with a dude in it stops the set as before
    Given the claude job "7f1a2b44" named "elle" with session "7f1a2b40-2000-4000-8000-000000000004" is live
    * > dude silo elle off
      | off: elle |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b44 |
      | rm 7f1a2b44 |

  Scenario: A command word that is no dude leaves the off to that command
    * > dude pomo off
      | was called with arguments |
      | exit 1 |

  Scenario: Loops off stops no dude
    * > dude loops off
      | exit 0 |
    * no claude call was made
