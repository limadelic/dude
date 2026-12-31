Feature: What the minion hook denies and allows

  @roster:stops
  Scenario Outline: The main session of dune.sage cannot make its <tool> call
    * > <call>
      | send the minion |

    Examples:
      | tool         | call                          |
      | Bash         | Bash(git log)                 |
      | Edit         | Edit(~/notes.md)              |
      | Write        | Write(~/notes.md)             |
      | Grep         | Grep(TODO)                    |
      | Glob         | Glob(*.md)                    |
      | WebSearch    | WebSearch(dude minion)        |
      | WebFetch     | WebFetch(https://example.com) |
      | NotebookEdit | NotebookEdit(~/notes.ipynb)   |

  @roster:stops
  Scenario Outline: <who> cannot make its Bash call
    * > Bash(git log)
      | send the minion |

    @dude:dude
    Examples:
      | who                 |
      | The dude named dude |

    @dude:bay.reed
    Examples:
      | who                     |
      | The dude named bay.reed |

  @roster:stops
  Scenario Outline: <who> can make its Bash call
    * > Bash(git log)
      | allowed |

    @dude:bay
    Examples:
      | who                                      |
      | A plain claude session, which is no dude |

    @minion
    Examples:
      | who                                      |
      | A minion, which does the work of a dude |

  @roster:stops
  Scenario: The main session of dune.sage is allowed SendMessage to a dude
    * > SendMessage(to bay.reed, hello)
      | allowed |
