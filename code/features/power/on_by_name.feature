@roster:named
Feature: On wakes a dude

  Scenario: A full dude name wakes that dude
    * > dude lime.birch on
      | on: lime.birch |

  Scenario: A command word that is also a dude name wakes the dude
    * > dude kiwi on
      | on: kiwi |

  Scenario: A fork name as separate words wakes the fork
    * > dude heron ⑂ pear on
      | on: heron ⑂ pear |

  Scenario: One role that is more than one dude wakes nothing
    * > dude maple on
      | more than one dude named maple: |
      | fig.maple                       |
      | pear.maple                      |

  Scenario: A set with a dude in it wakes the set as before
    * > dude date on
      | on: date |

  Scenario: A command word that is no dude leaves the on to that command
    * > dude twins on
      | Usage: dude twins |

  Scenario Outline: A dude with the name of a command takes on and off
    * > dude <words>
      | <out> |

    Examples:
      | words   | out                |
      | eli on  | on: eli            |
      | @eli on | on: eli            |
      | on eli  | on: eli            |
      | eli off | eli is off already |
