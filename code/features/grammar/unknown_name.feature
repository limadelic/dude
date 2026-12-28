@roster:order
Feature: A name that is no dude, with a command, says so

  Scenario Outline: <line> names no dude
    * > dude <line>
      | <out> |

    Examples:
      | line            | out                  |
      | nobody off      | failed: no dude named nobody |
      | nobody on       | failed: no dude named nobody |
      | nobody color    | failed: no dude named nobody |
      | nobody todos    | failed: no dude named nobody |
      | nobody todo     | failed: no dude named nobody |
      | nobody riley    | failed: no dude named nobody |
      | nobody rules    | failed: no dude named nobody |
      | nobody plans    | failed: no dude named nobody |
      | nobody plan hall | failed: no dude named nobody |
      | nobody cards    | failed: no dude named nobody |
      | nobody cat todos | failed: no dude named nobody |
      | cat nobody todo | failed: no dude named nobody |
      | nobody mv       | failed: no dude named nobody |
      | nobody tree     | failed: no dude named nobody |
      | off nobody      | failed: no dude named nobody |
      | on nobody       | failed: no dude named nobody |
      | color nobody    | failed: no dude named nobody |
      | todos nobody    | failed: no dude named nobody |
      | todo nobody     | failed: no dude named nobody |
      | nobody ls       | failed: no dude named nobody |
      | ls nobody       | failed: no dude named nobody |
      | mv nobody zed   | failed: no dude named nobody |

  Scenario Outline: <line> keeps its own answer
    * > dude <line>
      | <out> |

    Examples:
      | line                 | out                           |
      | help xyz             | Usage: dude FILTERS [COMMAND] |
      | local riley          | failed: No local for dude: ask dude to add your row. |
      | nobody "hello there" | Usage: dude FILTERS [COMMAND] |

  @roster:stops
  Scenario: A name that is no dude before hooks says so
    * > dude walter hooks on
      | failed: no dude named walter |
    * > ls -A ~/.claude
      """
      dude
      projects
      sessions
      """
