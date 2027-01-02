Feature: Hdd
  Hdd prints the sizes and the free space of the disk.

  Rule: Hdd prints the sizes and the free space

    @disk:measured
    Scenario: dude hdd prints the sizes, the change of a day and the free space
      * > dude hdd
        """
        free  116 GB
        dude  101 GB  +2 GB
        tmp   271 GB  -5 GB
        """

    @roster:alone @du
    Scenario: dude hdd with no measurement measures at once and prints the sizes
      * > dude hdd
        """
        free  116 GB
        dude  101 GB
        tmp   271 GB
        """
      * > ls ~/.claude/dude/disk*
        """
        $HOME/.claude/dude/disk.json
        $HOME/.claude/dude/disk.lock
        $HOME/.claude/dude/disk.log
        """

  Rule: A tool call starts the measurement of the hour

    @roster:stops @lock:due
    Scenario: A tool call starts the measurement of the hour
      * > dude minion
      * > ls ~/.claude/dude/disk*
        """
        $HOME/.claude/dude/disk.lock
        """
