@roster:stops
Feature: Hooks on with settings that are not JSON change nothing

  @settings:notjson
  Scenario: Dude hooks on changes nothing when settings are not valid JSON
    * > cp ~/.claude/settings.json ~/before
    * > dude hooks on
      | ~/.claude/settings.json is not valid JSON, repair it and type the command again |
    * > diff -s ~/before ~/.claude/settings.json
      | are identical |
