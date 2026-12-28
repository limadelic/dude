@roster:named
Feature: Rm, -rm and mv take a dude by its name alone

  Scenario: Rm after a full name takes that dude out
    * > dude lime.birch rm
      | removed: lime.birch |
    * > dude dom oak
      """
      🌰 oak
        ~fig.maple
        ~lime.birch
        ~pear.maple
        ~wren.egret
      """

  Scenario: Rm after a fork name with the fork mark takes the fork out
    * > dude "date ⑂ fig" rm
      | removed: date ⑂ fig |

  Scenario: Rm after a role that is more than one dude changes nothing
    * > dude maple rm
      """
      failed: more than one dude named maple: pear.maple, fig.maple
      """
    * > dude dom oak
      """
      🌰 oak
        ~fig.maple
        ~lime.birch
        ~pear.maple
        ~wren.egret
      """

  Scenario: -rm after a full name brings that dude back
    * > dude lime.birch rm
      """
      removed: lime.birch
      """
    * > dude lime.birch -rm
      | back: lime.birch |

  Scenario: -rm after a fork name with the fork mark brings the fork back
    * > dude date fig rm
      """
      removed: date ⑂ fig
      """
    * > dude "date ⑂ fig" -rm
      | back: date ⑂ fig |

  Scenario: Mv after a full name gives that dude the new name
    * > dude kiwi mv finch
      | kiwi is finch now |
    * > dude dom plum
      """
      🎳 plum
        ~date
        ~eli
        ~finch
        ~heron
      """

  Scenario: Mv after a role that is one dude gives that dude the new name
    * > dude birch mv sage
      | lime.birch is sage now |

  Scenario: Mv after a role that is more than one dude changes nothing
    * > dude maple mv sage
      """
      failed: more than one dude named maple: pear.maple, fig.maple
      """
    * > dude dom oak
      """
      🌰 oak
        ~fig.maple
        ~lime.birch
        ~pear.maple
        ~wren.egret
      """

  Scenario: Rm with numbers does not change
    * > dude rm 1 3
      | failed: rm needs a name |

  Scenario: Rm with the words the file takes no dude
    * > dude kiwi rm the file
      """
      Usage: dude FILTERS [COMMAND]
      """
    * > dude dom plum
      """
      🎳 plum
        ~date
        ~eli
        ~heron
        ~kiwi
      """
