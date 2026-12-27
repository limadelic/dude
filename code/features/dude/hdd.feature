@disk:measured
Feature: dude hdd shows where the disk goes

  Scenario: dude hdd prints the sizes, the change of a day and the free space
    * > dude hdd
      """
      dude  101 GB  +2 GB
      tmp   271 GB  -5 GB
      free  116 GB
      """
