@roster:stops
Feature: Hooks on with settings that are not JSON change nothing

  @settings:notjson
  Scenario: Settings that are not valid JSON change nothing
    * > dude hooks on
      | failed: settings.json is not valid JSON |
    * > cat ~/.claude/settings.json
      """
      { "theme": "dark",
      """
