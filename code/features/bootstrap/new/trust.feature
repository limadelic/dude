Feature: Trust

  Rule: A folder that claude trusts makes the dude

    @claude:trusts_fig
    Scenario: A folder that the claude trusts makes the dude
      * > cd ~/fig
      * > dude new robin
        | made: robin |

  Rule: A failed new leaves nothing and can be typed again

    @claude:broken_then_good @settings:yes
    Scenario: A failed new can be tried again
      * > dude new robin
        """
        the job did not start
        """
      * > dude ls
        | no dudes yet, make one with: dude new |
      * > dude new robin
        | made: robin |

  Rule: When claude is not ready, new says what to type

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
