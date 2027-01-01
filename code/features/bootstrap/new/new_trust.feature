Feature: New asks for trust and leaves nothing when it fails

  @claude:untrusted
  Scenario: An untrusted folder with no terminal fails
    * > dude new robin
      | Workspace not trusted. Run `claude` in        |
      | once and accept the trust prompt, then retry. |
    * > cat ~/.claude/dude/roster.json
      """
      cat: ~/.claude/dude/roster.json: No such file or directory
      """

  @claude:disclaimer
  Scenario: A claude that wants the disclaimer fails with the hint
    * > dude new walter
      """
      run `dude yolo` first
      """
    * > cat ~/.claude/dude/roster.json
      """
      cat: ~/.claude/dude/roster.json: No such file or directory
      """

  @claude:trusts_fig
  Scenario: A folder that the claude trusts makes the dude
    * > cd ~/fig
    * > dude new robin
      | made: robin |
