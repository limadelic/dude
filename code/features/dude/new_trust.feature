@roster:freenew
Feature: New asks for trust in the terminal and leaves nothing when it fails

  Scenario: An untrusted folder with no terminal fails and leaves nothing
    Given the claude trusts no folder
    * in the folder "fig"
    * > dude new robin
      | failed: Workspace not trusted. Run `claude` in $HOME/fig once and accept the trust prompt, then retry. |
    * the folder "fig/.claude/dudes/robin" is not in the home
    * there is no roster row of "robin"

  Scenario: A folder that the claude trusts makes the dude
    Given in the folder "fig"
    * the claude trusts "fig"
    * > dude new robin
      | made: robin |
