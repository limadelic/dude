@roster:stops
Feature: Hooks on a second time says they are on already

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
