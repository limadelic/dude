@roster:named
Feature: Rm, -rm and mv take a dude by its name alone

  Scenario: Rm after a full name takes that dude out
    * > dude lime.birch rm
      | removed: lime.birch |
      | exit 0 |
    * > dude dom oak
      | ~lime.birch |

  Scenario: Rm before a full name takes that dude out
    * > dude rm lime.birch
      | removed: lime.birch |
      | exit 0 |

  Scenario: Rm after a fork name with the fork mark takes the fork out
    * > dude "date ⑂ fig" rm
      | removed: date ⑂ fig |
      | exit 0 |
    * > dude dom plum -forks
      | (date ⑂ fig) |

  Scenario: Rm after a fork name as separate words takes the fork out
    * > dude date fig rm
      | removed: date ⑂ fig |
      | exit 0 |

  Scenario: Rm after a role that is one dude takes that dude out
    * > dude birch rm
      | removed: lime.birch |
      | exit 0 |

  Scenario: Rm before a role that is one dude takes that dude out
    * > dude rm birch
      | removed: lime.birch |
      | exit 0 |

  Scenario: Rm after a role that is more than one dude changes nothing
    * > dude maple rm
      | more than one dude named maple |
      | pear.maple |
      | fig.maple |
      | exit 1 |
    * > dude dom oak
      | pear.maple |
      | fig.maple |

  Scenario: -rm after a full name brings that dude back
    * > dude lime.birch rm
    * > dude lime.birch -rm
      | back: lime.birch |
      | exit 0 |

  Scenario: -rm before a full name brings that dude back
    * > dude lime.birch rm
    * > dude -rm lime.birch
      | back: lime.birch |
      | exit 0 |

  Scenario: -rm after a fork name with the fork mark brings the fork back
    * > dude date fig rm
    * > dude "date ⑂ fig" -rm
      | back: date ⑂ fig |
      | exit 0 |

  Scenario: -rm after a role finds the removed dude when another dude has that role
    * > dude egret rm
      | removed: wren.egret |
      | exit 0 |
    * the roster also has the silo "lark.egret" in dom "oak" with id "7f1a2b40-2000-4000-8000-000000000010"
    * > dude egret -rm
      | back: wren.egret |
      | exit 0 |
    * these claude calls were made
      | --bg --resume 7f1a2b40-2000-4000-8000-000000000009 |

  Scenario: -rm after a role that is more than one removed dude changes nothing
    * > dude egret rm
      | removed: wren.egret |
    * the roster also has the silo "lark.egret" in dom "oak" with id "7f1a2b40-2000-4000-8000-000000000010"
    * > dude lark.egret rm
      | removed: lark.egret |
    * > dude egret -rm
      | more than one dude named egret |
      | wren.egret |
      | lark.egret |
      | exit 1 |
    * > dude dom oak
      | ~wren.egret |
      | ~lark.egret |

  Scenario: Mv after a full name gives that dude the new name
    * > dude kiwi mv finch
      | kiwi is finch now |
      | exit 0 |
    * > dude dom plum
      | finch |
      | (kiwi) |

  Scenario: Mv after a role that is one dude gives that dude the new name
    * > dude birch mv sage
      | lime.birch is sage now |
      | exit 0 |

  Scenario: Mv after a fork name gives the fork the new name
    * > dude date ⑂ fig mv date ⑂ fog
      | date ⑂ fig is date ⑂ fog now |
      | exit 0 |

  Scenario: Mv after a role that is more than one dude changes nothing
    * > dude maple mv sage
      | more than one dude named maple |
      | exit 1 |
    * > dude dom oak
      | pear.maple |
      | fig.maple |

  Scenario: Mv after a name to a dom moves that dude there
    * the job "7f1a2b40" of session "7f1a2b40-2000-4000-8000-000000000001" has these keys
      | key  | value |
      | name | kiwi  |
    * > dude kiwi mv oak
      | moved kiwi |
      | exit 0 |
    * > dude dom oak
      | kiwi |

  Scenario: Mv after a name to a dom with the word dom moves that dude there
    * the job "7f1a2b41" of session "7f1a2b40-2000-4000-8000-000000000002" has these keys
      | key  | value |
      | name | heron |
    * > dude heron mv dom oak
      | moved heron |
      | exit 0 |
    * > dude dom oak
      | heron |

  Scenario: Loops rm with numbers does not change
    * > dude loops rm 1 3 4
      | loops error: no loop 1 |
      | exit 1 |

  Scenario: Nags rm does not change
    * > dude nags rm
      | exit 0 |

  Scenario: A set of nags with a rm number does not change
    * > dude dom plum nags rm 1
      | exit 1 |

  Scenario: Rm with numbers does not change
    * > dude rm 1 3
      | failed: rm needs a name |
      | exit 1 |

  Scenario: Rm with one number does not change
    * > dude rm 1
      | failed: rm needs a name |
      | exit 1 |

  Scenario: Rm with the words the file takes no dude
    * > dude kiwi rm the file
      | exit 1 |
    * > dude dom plum
      | kiwi |
