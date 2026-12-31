Feature: How to send a minion

  @roster:stops
  Scenario: The main session of a dude cannot send a minion in the foreground
    * > Agent(read the plan, model haiku, in the foreground)
      | send the minion in the background |

  @roster:stops
  Scenario: The main session of a dude cannot send a fork
    * > Agent(read the plan, type fork)
      | send a haiku minion, not a fork |

  @roster:stops
  Scenario: The main session of a dude cannot send a minion that is not on haiku
    * > Agent(read the plan, model sonnet)
      | send the minion with model haiku |

  @roster:stops
  Scenario: The main session of a dude cannot send a minion with no owner in the prompt
    * > Agent(write it, type tower, model haiku)
      | open the prompt with owner: NAME, one of @reed |

  @roster:stops
  Scenario: The main session of a dude cannot send a minion for the job of reed
    * > Agent(owner: reed, type tower, model haiku)
      | that is the job of @reed, send it there |

  @roster:stops
  Scenario: The main session of a dude can send a minion on haiku in the background
    * > Agent(read the plan, model haiku)
      | allowed |

  @roster:agents
  Scenario: The main session of a dude can send a minion on haiku from its own agent file
    * > Agent(read the plan, type keeper, model haiku)
      | allowed |

  @roster:agents
  Scenario: The main session of a dude can send a minion on haiku from the agent file of the work
    * > cd ~/dune
      | $HOME/dune |
    * > Agent(read the plan, type scout, model haiku)
      | allowed |

  @roster:agents
  Scenario: The main session of a dude can send a minion whose agent file has no text
    * > Agent(read the plan, type ranger)
      | allowed |
