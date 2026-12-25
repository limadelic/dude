@roster:renaming
Feature: Mv gives a dude a new name

  Scenario: A name that is no dom is the new name of the dude and its forks
    * > dude otter mv wren
      | otter is wren now |
      | exit 0 |
    * > dude dom fig
      | wren |
      | wren ⑂ dew |
      | (otter) |
    * the rows come in this order
      | reed |
      | wren |
      | wren ⑂ dew |

  Scenario: The home folder and the agent file get the new name
    * > dude otter mv wren
    * these files are in the home
      | fig/.claude/silos/wren/.claude/agents/wren.md |
      | (fig/.claude/silos/otter) |

  Scenario Outline: Ls shows the new name of a dude in a dom
    * > dude <sentence>
      | otter is wren now |
      | exit 0 |
    * > dude ls
      | fig |
      | wren |
      | wren ⑂ dew |
      | (otter) |
      | exit 0 |

    Examples:
      | sentence      |
      | otter mv wren |
      | mv otter wren |

  Scenario: A dude with a new name keeps its session
    * > dude otter mv wren
    * > dude wren off
      | off: wren |
      | exit 0 |
    * > dude wren on
      | on: wren |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b30 |
      | rm 7f1a2b30 |
      | --bg --name wren --resume 7f1a2b30-3000-4000-8000-000000003001 --add-dir $HOME/fig/.claude/silos/wren --agent wren |

  Scenario: A parked dude that is renamed comes back with its new folder and agent
    * > dude otter off
      | off: otter |
      | exit 0 |
    * > dude otter mv wren
    * > dude wren on
      | on: wren |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b30 |
      | rm 7f1a2b30 |
      | --bg --name wren --resume 7f1a2b30-3000-4000-8000-000000003001 --add-dir $HOME/fig/.claude/silos/wren --agent wren |

  Scenario: A fork alone gets the name as typed
    * > dude otter ⑂ dew mv otter ⑂ fog
      | otter ⑂ dew is otter ⑂ fog now |
      | exit 0 |
    * > dude dom fig
      | otter |
      | otter ⑂ fog |
      | (dew) |

  Scenario Outline: A name that is taken changes nothing
    * > dude otter mv <name>
      | failed: |
      | <name> |
      | exit 1 |
    * > dude dom fig
      | otter |
      | otter ⑂ dew |

    Examples:
      | name   | why                    |
      | reed   | live                   |
      | finch  | no session             |
      | heron  | removed                |
      | lark   | its fork name is taken |

  Scenario: A set of more than one dude gets no new name
    * > dude dom plum mv wren
      | failed: |
      | exit 1 |
    * > dude dom plum
      | crow |
      | jay |
      | (wren) |

  Scenario: An idol gets a new name
    * > dude fig.oak mv fig.elm
      | fig.oak is fig.elm now |
      | exit 0 |
    * > dude dom fig
      | fig.elm |
      | (fig.oak) |
