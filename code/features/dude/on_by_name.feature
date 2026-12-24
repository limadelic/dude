@roster:named
Feature: On wakes a dude by its name, with no silo word

  Scenario: A full dude name wakes that dude
    * > dude elita.benito on
      | on: elita.benito |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000006 |

  Scenario: A command word that is also a dude name wakes the dude
    * > dude eli on
      | on: eli |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000001 |

  Scenario: A fork name as one quoted argument wakes the fork
    * > dude "silo ⑂ local" on
      | on: silo ⑂ local |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000003 |

  Scenario: A fork name as separate words wakes the fork
    * > dude silo ⑂ local on
      | on: silo ⑂ local |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000003 |

  Scenario: On before the name wakes the dude
    * > dude on eli
      | on: eli |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000001 |

  Scenario: Two words with a fork mark between them name the fork
    * > dude silo local on
      | on: silo ⑂ local |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000003 |

  Scenario: One word that is the role of one dude wakes that dude
    * > dude benito on
      | on: elita.benito |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000006 |

  Scenario: One role that is more than one dude wakes nothing
    * > dude arana on
      | mill.arana quijote.arana |
      | exit 1 |
    * no claude call was made

  Scenario: A name that no dude has fails
    * > dude gecko on
      | no dude named gecko |
      | exit 1 |
    * no claude call was made

  Scenario: A set with a dude in it wakes the set as before
    * > dude silo elle on
      | on: elle |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000004 |

  Scenario: A command with on inside does not change
    * > dude tell bob on
      | exit 1 |
    * no claude call was made

  Scenario: A command word that is no dude leaves the on to that command
    * > dude pomo on
      | was called with arguments |
      | exit 1 |
