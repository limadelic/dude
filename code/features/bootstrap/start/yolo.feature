Feature: Yolo

  Rule: Yolo opens the agent view with no prompts

    @roster:whoami @claude:echo
    Scenario: Yolo starts the agent view with the skip flag
      * > dude yolo
        | --dangerously-skip-permissions |

  Rule: A closed folder says what to type to open it

    @roster:finches
    Scenario: A closed ~/.claude says what to type, and that opens it
      * > chmod u-rwx ~/.claude
      * > dude ls
        | no access to ~/.claude, type: chmod u+rwX |
      * > chmod u+rwX ~/.claude
      * > dude ls
        | 🎳 plum |
        | 1  plum |

  Rule: A session made by hand is a dude too

    @roster:nodomlive
    Scenario: Rm takes out a session made by hand
      * > dude wren rm
        """
        removed: wren
        """
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """

    @roster:nodomlive
    Scenario: -rm brings back a session made by hand
      * > dude wren rm
        """
        removed: wren
        """
      * > dude wren -rm
        """
        back: wren
        """
      * > dude ls
        """
          1  wren
        """

    @roster:nodomlive
    Scenario: Off turns off a session made by hand
      * > dude wren off
        """
        off: wren
        """

    @roster:nodomlive
    Scenario: On brings back a session made by hand
      * > dude wren off
        """
        off: wren
        """
      * > dude wren on
        """
        on: wren
        """

    @roster:nodomlive
    Scenario: Color colors a session made by hand
      * > dude wren color red
        """
          wren
        """

    @roster:alone
    Scenario: Rm crosses the session off the list
      * > dude rm dude
        | removed: dude |
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """

  Rule: The default dude made by hand goes off and on

    @roster:handmade
    Scenario: Off with no name stops the default dude
      * > dude off
        | off: dude |
      * > dude dude.code on
        | dude.code is on already |

    @roster:handmade
    Scenario: On with no name starts the default dude
      * > dude off
        | off: dude |
      * > dude dude.code off
        | off: dude.code |
      * > dude on
        | on: dude |
      * > dude dude.code off
        | dude.code is off already |

  Rule: With no claude or with words yolo says so

    @roster:whoami @claude:none
    Scenario: With no claude yolo says so
      * > dude yolo
        | command not found: claude |

    @roster:whoami @claude:echo
    Scenario Outline: Yolo takes nothing after it, for <words>
      * > dude yolo <words>
        """
        Usage: dude FILTERS [COMMAND]
        """

      Examples:
        | words        |
        | opus         |
        | --model opus |
