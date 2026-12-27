@disk:measured
Feature: dude hdd shows where the disk goes

  Scenario: dude hdd prints the dude folder, tmp and the free space
    * > dude hdd
      """
      dude  101 GB
      tmp   271 GB
      free  116 GB
      """
