Feature: dude hdd shows where the disk goes

  @disk:measured
  Scenario: dude hdd prints the sizes, the change of a day and the free space
    * > dude hdd
      """
      dude  101 GB  +2 GB
      tmp   271 GB  -5 GB
      free  116 GB
      """

  @roster:alone
  Scenario: dude hdd with no measurement starts the first one
    * > dude hdd
      """
      no measurement yet
      """
    * > ls ~/.claude/dude/disk*
      """
      $HOME/.claude/dude/disk.lock
      """
