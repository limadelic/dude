Feature: Hdd
  Hdd prints the free space, and the sizes of dude and of tmp, the folder of temporary files, with how much they changed in a day.

  Rule: Hdd prints the sizes and the free space

    @disk:measured
    Scenario: dude hdd prints the sizes, how much they changed in a day, and the free space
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

  Rule: The first tool call of an hour starts to measure the disk

    @roster:stops @lock:due
    Scenario: A tool call starts to measure the disk when the hour has no measurement
      * > dude minion
      * > ls ~/.claude/dude/disk*
        """
        $HOME/.claude/dude/disk.lock
        """
