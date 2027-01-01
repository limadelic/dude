@roster:order
Feature: A name that is no dude, with a command, says so

  Scenario Outline: <line> names no dude
    * > dude <line>
      | <out> |

    Examples:
      | line             | out                  |
      | nobody off       | no dude named nobody |
      | nobody on        | no dude named nobody |
      | nobody color     | no dude named nobody |
      | nobody todos     | no dude named nobody |
      | nobody todo      | no dude named nobody |
      | nobody riley     | no dude named nobody |
      | nobody rules     | no dude named nobody |
      | nobody plans     | no dude named nobody |
      | nobody plan hall | no dude named nobody |
      | nobody cards     | no dude named nobody |
      | nobody cat todos | no dude named nobody |
      | cat nobody todo  | no dude named nobody |
      | nobody mv        | no dude named nobody |
      | nobody tree      | no dude named nobody |
      | off nobody       | no dude named nobody |
      | on nobody        | no dude named nobody |
      | color nobody     | no dude named nobody |
      | todos nobody     | no dude named nobody |
      | todo nobody      | no dude named nobody |
      | nobody ls        | no dude named nobody |
      | ls nobody        | no dude named nobody |
      | mv nobody zed    | no dude named nobody |

  Scenario Outline: <line> gets its own answer
    * > dude <line>
      | <out> |

    Examples:
      | line                 | out                                          |
      | help xyz             | Usage: dude FILTERS [COMMAND]                |
      | local riley          | no local here or above, start one with: dude set KEY WORDS |
      | nobody "hello there" | no dude named nobody, type: dude new nobody, or dude help for the commands |
      | lst                  | no dude named lst, type: dude new lst, or dude help for the commands |

  @roster:stops
  Scenario: A name that is no dude with hooks on says so and writes no settings.json
    * > dude walter hooks on
      | no dude named walter |
    * > ls -A ~/.claude
      """
      agents
      dude
      projects
      sessions
      """
