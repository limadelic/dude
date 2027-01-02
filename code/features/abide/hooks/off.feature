@roster:stops
Feature: Off

  Rule: Hooks off gives back the settings of before on

    Scenario Outline: Dude hooks on, then off, gives back <settings>
      * > cp ~/.claude/settings.json ~/before
      * > dude hooks on
        """
        hooks are on
        """
      * > dude hooks off
        | hooks are off |
      * > diff -s ~/before ~/.claude/settings.json
        | are identical |

      @settings:hooksonoff
      Examples: the settings with no hooks of their own
        | settings                                |
        | the settings with no hooks of their own |

      @settings:userhooks
      Examples: the settings with the hooks of the user
        | settings                                  |
        | the settings with the hooks of the user   |

  Rule: Hooks off with no hooks says it is off already

    @settings:nohooks
    Scenario: Hooks off with no hooks changes nothing and says it is off already
      * > cp ~/.claude/settings.json ~/before
      * > dude hooks off
        | hooks are off already |
      * > diff -s ~/before ~/.claude/settings.json
        | are identical |
