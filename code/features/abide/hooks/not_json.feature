@roster:stops
Feature: Hooks on with settings that are not JSON change nothing

  @settings:notjson
  Scenario: Dude hooks on changes nothing when settings are not valid JSON
    * > cp ~/.claude/settings.json ~/before
    * > dude hooks on
      | settings.json is not valid JSON |
    * > diff -s ~/before ~/.claude/settings.json
      | are identical |
