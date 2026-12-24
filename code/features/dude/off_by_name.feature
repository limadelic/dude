@roster:named
Feature: Off stops a dude by its name, with no silo word

  Scenario: A full dude name stops that dude
    Given the claude job "7f1a2b46" named "lime.birch" with session "7f1a2b40-2000-4000-8000-000000000006" is live
    * > dude lime.birch off
      | off: lime.birch |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b46 |
      | rm 7f1a2b46 |

  Scenario: A fork name as one quoted argument stops the fork
    Given the claude job "7f1a2b43" named "heron ⑂ pear" with session "7f1a2b40-2000-4000-8000-000000000003" is live
    * > dude "heron ⑂ pear" off
      | off: heron ⑂ pear |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b43 |
      | rm 7f1a2b43 |

  Scenario: A fork name as separate words stops the fork
    Given the claude job "7f1a2b43" named "heron ⑂ pear" with session "7f1a2b40-2000-4000-8000-000000000003" is live
    * > dude heron ⑂ pear off
      | off: heron ⑂ pear |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b43 |
      | rm 7f1a2b43 |

  Scenario: Two words with no fork mark between them name the fork
    Given the claude job "7f1a2b43" named "heron ⑂ pear" with session "7f1a2b40-2000-4000-8000-000000000003" is live
    * > dude heron pear off
      | off: heron ⑂ pear |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b43 |
      | rm 7f1a2b43 |

  Scenario: One word that is the role of one dude stops that dude
    Given the claude job "7f1a2b46" named "lime.birch" with session "7f1a2b40-2000-4000-8000-000000000006" is live
    * > dude birch off
      | off: lime.birch |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b46 |
      | rm 7f1a2b46 |

  Scenario: One role that is more than one dude stops nothing
    * > dude maple off
      | fig.maple pear.maple |
      | exit 1 |
    * no claude call was made

  Scenario: A name that no dude has fails
    * > dude gecko off
      | no dude named gecko |
      | exit 1 |
    * no claude call was made

  Scenario: Off before the name stops the dude
    Given the claude job "7f1a2b41" named "kiwi" with session "7f1a2b40-2000-4000-8000-000000000001" is live
    * > dude off kiwi
      | off: kiwi |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b41 |
      | rm 7f1a2b41 |

  Scenario: A set with a dude in it stops the set as before
    Given the claude job "7f1a2b44" named "date" with session "7f1a2b40-2000-4000-8000-000000000004" is live
    * > dude silo date off
      | off: date |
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
