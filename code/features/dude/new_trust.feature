@roster:freenew
Feature: New asks for trust in the terminal and leaves nothing when it fails

  Scenario: From the home folder a yes makes the dude
    Given from the home folder
    * dude new robin on a terminal, answering yes
      | made: robin |
      | exit 0 |

  Scenario: From the home folder a no fails and leaves nothing
    Given from the home folder
    * dude new robin on a terminal, answering no
      | failed: Workspace not trusted. The home directory is trusted one session at a time — start this from an interactive terminal there, or from a project directory. |
      | exit 1 |
    * the folder ".claude/dudes/robin" is not in the home
    * there is no roster row of "robin"

  Scenario: Ctrl-c at the prompt leaves nothing, and the next try makes the dude
    Given from the home folder
    * dude new robin on a terminal, answering ctrl-c
      | failed: interrupted |
      | exit 1 |
    * the folder ".claude/dudes/robin" is not in the home
    * there is no roster row of "robin"
    * dude new robin on a terminal, answering yes
      | made: robin |
      | exit 0 |

  Scenario: An untrusted folder with no terminal fails and leaves nothing
    Given the claude trusts no folder
    * in the folder "fig"
    * > dude new robin
      | failed: Workspace not trusted. Run `claude` in $HOME/fig once and accept the trust prompt, then retry. |
      | exit 1 |
    * the folder "fig/.claude/dudes/robin" is not in the home
    * there is no roster row of "robin"

  Scenario: A folder that the claude trusts makes the dude
    Given in the folder "fig"
    * the claude trusts "fig"
    * > dude new robin
      | made: robin |
      | exit 0 |

  Scenario: The session start hook of a new dude prints its files
    Given in the folder "fig"
    * > dude new robin
      | made: robin |
    * the hooks of the claude call of "robin" print
      """
      You are robin.
      # robin
      """
    * > dude help
    * the output has no word "home_file"
