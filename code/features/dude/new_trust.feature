Feature: New asks for trust and leaves nothing when it fails

  @claude:untrusted
  Scenario: An untrusted folder with no terminal fails
    * > dude new robin
      | failed: Workspace not trusted. Run `claude` in |
      | once and accept the trust prompt, then retry. |
    * > dude ls
      """
      """

  @claude:trusts_fig
  Scenario: A folder that the claude trusts makes the dude
    * > dude new robin
      | made: robin |
