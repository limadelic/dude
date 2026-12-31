@dude:dune.sage
Feature: How to send a minion

  @roster:stops
  Scenario: The main session of dune.sage cannot send a minion in the foreground
    * > Agent(read the plan, model haiku, in the foreground)
      | send the minion in the background |

  @roster:stops
  Scenario: The main session of dune.sage cannot send a fork
    * > Agent(read the plan, type fork)
      | send a haiku minion, not a fork |

  @roster:stops
  Scenario: The main session of dune.sage cannot send a minion that is not on haiku
    * > Agent(read the plan, model sonnet)
      | send the minion with model haiku |

  @roster:stops
  Scenario: The main session of dune.sage cannot send tower, the minion of reed, when the prompt names no owner
    * > Agent(write it, type tower, model haiku)
      | open the prompt with owner: NAME, one of @reed |

  @roster:stops
  Scenario: The main session of dune.sage cannot send a minion for the job of reed
    * > Agent(owner: reed, type tower, model haiku)
      | that is the job of @reed, send it there |

  @roster:stops
  Scenario: The main session of dune.sage can send a minion on haiku in the background
    * > Agent(read the plan, model haiku)
      | allowed |

  @roster:agents
  Scenario: The main session of dune.sage can send keeper on haiku, an agent file in ~/.claude/agents
    * > cat ~/.claude/agents/keeper.md
      | model: haiku |
    * > Agent(read the plan, type keeper, model haiku)
      | allowed |

  @roster:agents
  Scenario: The main session of dune.sage can send scout: the scout of ~/dune, on haiku, wins over the scout of the home, on sonnet
    * > cat ~/.claude/agents/scout.md
      | model: sonnet |
    * > cd ~/dune
      | $HOME/dune |
    * > cat ~/dune/.claude/agents/scout.md
      | model: haiku |
    * > Agent(read the plan, type scout, model haiku)
      | allowed |

  @roster:agents
  Scenario: The main session of dune.sage can send ranger, which has no agent file
    * > Agent(read the plan, type ranger)
      | allowed |
