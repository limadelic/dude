@roster:stops
Feature: Hooks
  A hook is a script that Claude Code runs at an event, like a tool call.
  Hooks on puts the hooks of dude in the settings, and hooks off gives back the settings of before.

  Rule: Hooks on and then off gives back the settings as they were

    Scenario Outline: Hooks on, then off, gives back <settings> as they were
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

  Rule: Hooks on a second time says so and changes nothing

    Scenario: Hooks on two times says it the second time
      * > dude hooks on
        """
        hooks are on
        """
      * > dude hooks on
        | hooks are on already |

    @settings:hooksonoff
    Scenario: Hooks on two times puts each hook in only one time
      * > dude hooks on
        """
        hooks are on
        """
      * > dude hooks on
        | hooks are on already |
      * > grep -c command ~/.claude/settings.json
        """
        12
        """

  Rule: Hooks off with no hooks says it is off already

    @settings:nohooks
    Scenario: Hooks off with no hooks changes nothing and says it is off already
      * > cp ~/.claude/settings.json ~/before
      * > dude hooks off
        | hooks are off already |
      * > diff -s ~/before ~/.claude/settings.json
        | are identical |

  Rule: Settings that are not JSON change nothing

    @settings:notjson
    Scenario: Dude hooks on changes nothing when settings are not valid JSON
      * > cp ~/.claude/settings.json ~/before
      * > dude hooks on
        | ~/.claude/settings.json is not valid JSON, repair it and type the command again |
      * > diff -s ~/before ~/.claude/settings.json
        | are identical |

  Rule: Any other word prints the usage

    Scenario: Any other word prints the usage
      * > dude hooks nope
        | Usage: dude hooks [on\|off] |
      * > ls -A ~/.claude
        """
        agents
        dude
        projects
        sessions
        """
