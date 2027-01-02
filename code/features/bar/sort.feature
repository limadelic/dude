Feature: Bar sort
  Bar sort lists the pieces, each on or off.
  The pieces that you name come first.

  Rule: Sort lists the pieces, the named ones first

    @roster:whoami
    Scenario: Sort lists the pieces
      * > dude bar sort
        """
        bar off
        brain on
        pomo off
        sun on
        moon on
        models on
        account off
        """

    @roster:whoami
    Scenario: Sort puts the named pieces first
      * > dude bar sort models usage
        """
        bar off
        models on
        sun on
        moon on
        brain on
        pomo off
        account off
        """

    @roster:whoami
    Scenario: Sort takes the brain by its word
      * > dude bar sort models brain usage
        """
        bar off
        models on
        brain on
        sun on
        moon on
        pomo off
        account off
        """

    @roster:whoami @bar:models_off
    Scenario: Sort keeps a piece that is off
      * > dude bar sort usage
        """
        bar off
        sun on
        moon on
        brain on
        pomo off
        models off
        account off
        """

  Rule: Sort takes no name

    @roster:barnamed
    Scenario: dude lark bar sort is refused for a switch or sort
      * > dude lark bar sort
        """
        bar sort takes no name
        """
