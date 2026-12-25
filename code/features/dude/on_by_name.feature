@roster:named
Feature: On wakes a dude by its name, with no silo word

  Scenario: A full dude name wakes that dude
    * > dude lime.birch on
      | on: lime.birch |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000006 |

  Scenario: A command word that is also a dude name wakes the dude
    * > dude kiwi on
      | on: kiwi |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000001 |

  Scenario: A fork name as one quoted argument wakes the fork
    * > dude "heron ⑂ pear" on
      | on: heron ⑂ pear |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000003 |

  Scenario: A fork name as separate words wakes the fork
    * > dude heron ⑂ pear on
      | on: heron ⑂ pear |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000003 |

  Scenario: On before the name wakes the dude
    * > dude on kiwi
      | on: kiwi |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000001 |

  Scenario: Two words with a fork mark between them name the fork
    * > dude heron pear on
      | on: heron ⑂ pear |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000003 |

  Scenario: One word that is the role of one dude wakes that dude
    * > dude birch on
      | on: lime.birch |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000006 |

  Scenario: One role that is more than one dude wakes nothing
    * > dude maple on
      | fig.maple pear.maple |
      | exit 1 |
    * no claude call was made

  Scenario: A name that no dude has fails
    * > dude gecko on
      | no dude named gecko |
      | exit 1 |
    * no claude call was made

  Scenario: A set with a dude in it wakes the set as before
    * > dude date on
      | on: date |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000004 |

  Scenario: A command with on inside does not change
    * > dude tell ash on
      | exit 1 |
    * no claude call was made

  Scenario: A command word that is no dude leaves the on to that command
    * > dude twins on
      | was called with arguments |
      | exit 1 |

  Scenario Outline: A dude with the name of a command takes on and off
    Given the roster also has the dude "eli"
    * > dude <sentence>
      | <answer> |
      | exit 0 |
    Examples:
      | sentence | answer             |
      | eli off  | eli is off already |
      | eli on   | on: eli            |
      | on eli   | on: eli            |
      | @eli on  | on: eli            |

  Scenario: The command eli stays the command
    Given the roster also has the dude "eli"
    * > dude eli
    * no claude call was made

  Scenario: A command that takes on and off keeps its command over a dude of that name
    Given the roster also has the dude "bar"
    * > dude bar on
      | bar is on |
      | exit 0 |
    * no claude call was made

  Scenario: The @ takes the dude, also when the command takes on and off
    Given the roster also has the dude "bar"
    * > dude @bar on
      | on: bar |
      | exit 0 |
