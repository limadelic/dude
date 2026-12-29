Feature: dude hdd shows where the disk goes

  @disk:measured
  Scenario: dude hdd prints the sizes, the change of a day and the free space
    * > dude hdd
      """
      dude  101 GB  +2 GB
      tmp   271 GB  -5 GB
      free  116 GB
      """

  @roster:alone @du
  Scenario: dude hdd with no measurement measures at once and prints the sizes
    * > dude hdd
      """
      dude  101 GB
      tmp   271 GB
      free  116 GB
      """
    * > ls ~/.claude/dude/disk*
      """
      $HOME/.claude/dude/disk.json
      $HOME/.claude/dude/disk.lock
      $HOME/.claude/dude/disk.log
      """

  @roster:stops @hook:bash_of_plain_claude @lock:due
  Scenario: A tool call starts the measurement of the hour
    * > dude minion
    * > ls ~/.claude/dude/disk*
      """
      $HOME/.claude/dude/disk.lock
      """
