Feature: dude hdd shows where the disk goes

  @disk:measured
  Scenario: dude hdd prints the sizes, the change of a day and the free space
    * > dude hdd
      """
      dude  101 GB  +2 GB
      tmp   271 GB  -5 GB
      free  116 GB
      """

  @roster:alone @lock:due
  Scenario: dude hdd with no measurement starts the first one
    * > dude hdd
      """
      no measurement yet
      """
    * > ls ~/.claude/dude/disk*
      """
      $HOME/.claude/dude/disk.lock
      """

  @roster:alone @du @lock:due
  Scenario: dude hdd prints the sizes that the first measurement found
    * > dude hdd
      """
      no measurement yet
      """
    * > dude hdd
      """
      dude  101 GB
      tmp   271 GB
      free  116 GB
      """

  @roster:stops @hook:bash_of_plain_claude @lock:due
  Scenario: A tool call starts the measurement of the hour
    * > dude minion
    * > ls ~/.claude/dude/disk*
      """
      $HOME/.claude/dude/disk.lock
      """
