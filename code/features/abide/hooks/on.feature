@roster:stops
Feature: On

  Rule: Hooks on a second time says so and changes nothing

    Scenario: Hooks on two times says it the second time
      * > dude hooks on
        """
        hooks are on
        """
      * > dude hooks on
        | hooks are on already |

    @settings:hooksonoff
    Scenario: Hooks on two times leaves the settings as one time does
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
