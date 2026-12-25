Feature: Twins lists the sessions that share a name and the ones out of a dom

  @roster:doubled
  Scenario: Two sessions with one name are twins, with the color of each
    * > dude twins
      | "name":      | plum.finch |
      | "sessionId": | 5e7c0a10-0901-4000-8000-000000000901 |
      | "sessionId": | 5e7c0a10-0902-4000-8000-000000000902 |
    * > dude twins
      | "color": "red" |
      | "color": null  |
      | exit 0         |

  @roster:doubled
  Scenario: A fork, and one session in two rows, are no twins
    * > dude twins
      | (⑂ tern)   |
      | (fig.wren) |

  @roster:doubled
  Scenario: A session in a folder that is no dom is a stray
    * > dude twins
      | fig.lark      |
      | $HOME/tmp/fig |

  @roster:doubled
  Scenario: With no claude on the path it says so
    Given claude is not on the PATH
    * > dude twins
      | failed: claude is not on PATH |
      | exit 1                        |
