@roster:stops
Feature: Hooks off gives back the settings that were there before on

  @settings:hooksonoff
  Scenario: Hooks on then off gives back the same settings
    * > dude hooks on
      """
      hooks are on
      """
    * > dude hooks off
      | hooks are off |
    * > cat ~/.claude/settings.json
      | dark |
      | CLAUDE_X |

  @settings:nohooks
  Scenario: Hooks off with no hooks changes nothing and says it is off already
    * > dude hooks off
      | hooks are off already |
    * > cat ~/.claude/settings.json
      | dark |

  @settings:userhooks
  Scenario: Hooks off gives back the user hooks
    * > dude hooks on
      """
      hooks are on
      """
    * > dude hooks off
      """
      hooks are off
      """
    * > cat ~/.claude/settings.json
      | dark |
      | /usr/local/bin/mine check |
      | /usr/local/bin/mine save |
      | /usr/local/bin/mine start |
