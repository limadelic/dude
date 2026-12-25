@roster:sharing
Feature: A clone that shares the home of its idol keeps that home

  Scenario: A rename of a clone keeps the home and the agent of the idol
    * > dude fig.wren mv fig.dew
      | fig.wren is fig.dew now |
      | exit 0 |
    * these files are in the home
      | fig/.claude/silos/wren/.claude/agents/wren.md |
      | (fig/.claude/silos/dew) |
      | (fig/.claude/silos/wren/.claude/agents/dew.md) |
    * the roster row of "wren" is
      | id      | 7f1a2b31-0001-4000-8000-000000000001 |
      | emoji   | 🪨                                  |
      | dom     | fig                                  |
      | type    | idol                                 |
      | home    | $HOME/fig/.claude/silos/wren         |
    * the roster row of "fig.dew" is
      | id      | 7f1a2b31-0002-4000-8000-000000000002 |
      | emoji   | 🪨                                  |
      | dom     | fig                                  |
      | parent  | wren                                 |
      | home    | $HOME/fig/.claude/silos/wren         |
    * there is no roster row of "fig.wren"
