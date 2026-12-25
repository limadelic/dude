@roster:retired
Feature: Rm takes dudes out, and -rm brings them back

  Scenario: rm shows the dude struck
    * > dude otter rm
      | removed: otter |
      | exit 0 |
    * > dude ls otter
      | ~otter |
      | exit 0 |
    * > dude dom plum
      | ~otter |
      | heron |

  Scenario: -rm brings the dude back
    * > dude otter rm
    * > dude otter -rm
      | back: otter |
      | exit 0 |
    * > dude dom plum
      | otter |

  Scenario: Ls shows the dude the same before rm and after -rm
    * > dude ls otter
      | otter |
      | (~otter) |
    * the output is kept
    * > dude otter rm
    * > dude ls otter
      | ~otter |
    * > dude otter -rm
    * > dude ls otter
      | exit 0 |
    * the output is the kept one

  Scenario: Rm stops the dude and -rm resumes it by its session
    * > dude otter rm
    * > dude otter -rm
      | back: otter |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b01 |
      | rm 7f1a2b01 |
      | --bg --name otter --resume 7f1a2b01-1000-4000-8000-000000001000 |

  Scenario: -rm of a dude that does not come up keeps its row and exits 1
    * > dude otter rm
      | removed: otter |
      | exit 0 |
    * the claude launches do not come up
    * > dude otter -rm
      | failed: otter: not live after 60 s, state no job |
      | exit 1 |
    * the off.json has the dude "otter"

  Scenario: -rm of a live dude with a parked row launches nothing
    * > dude otter rm
      | removed: otter |
      | exit 0 |
    * the claude job "7f1a2b01" named "otter" with session "7f1a2b01-1000-4000-8000-000000001000" is live
    * the job "7f1a2b01" of session "7f1a2b01-1000-4000-8000-000000001000" has these keys
      | key  | value |
      | name | otter |
    * the parked dude "otter" is in off.json with id "7f1a2b01-1000-4000-8000-000000001000"
    * > dude otter -rm
      | back: otter |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b01 |
      | rm 7f1a2b01 |

  Scenario: Rm does not take out a busy dude, and it stays unstruck
    Given the claude job "7f1a2b02" is busy
    * > dude heron rm
      | failed: heron: busy |
      | exit 1 |
    * > dude dom plum
      | heron |
      | (~heron) |
    * no claude call was made

  Scenario: A dude that does not stop fails and shows struck
    * > dude gull rm
      | failed: |
      | exit 1 |
    * > dude dom plum
      | ~gull |
      | heron |

  Scenario: Rm takes out each dude of the set
    * > dude forks rm
      | removed: heron ⑂ dew |
      | removed: heron ⑂ mist |
      | exit 0 |
    * > dude dom plum
      | heron |
      | (dew) |
      | (mist) |

  Scenario: Rm after a dom shows the dudes of that dom struck
    * > dude dom elm rm
      | removed: elm.fern |
      | exit 0 |
    * > dude ls
      | ~elm |
      | ~elm.fern |
      | heron |

  Scenario: Rm after a dom shows the dom struck in every list
    * > dude dom elm rm
    * > dude ls
      | ~🌳 elm |
      | ~elm |
      | ~elm.fern |
      | heron |
    * > dude doms
      | ~🌳 elm |
    * > dude doms
      | 🌳 elm | 2 |
    * > dude dom elm
      | ~🌳 elm |
      | ~elm |
      | ~elm.fern |
      | exit 0 |

  Scenario: A dom that is not in the roster is unknown
    * > dude dom gecko
      | unknown dom: gecko |
      | exit 1 |

  Scenario: -rm on the dom shows its dudes plain again
    * > dude dom elm rm
    * > dude dom elm -rm
      | back: 🌳 elm |
      | exit 0 |
    * > dude ls
      | elm.fern |
      | (~elm.fern) |
      | heron |

  Scenario: Rm of a dude leaves the neighbour whose name it contains plain
    * > dude elm.fern rm
      | removed: elm.fern |
      | exit 0 |
    * > dude ls
      | ~elm.fern |
      | elm |
      | (~elm) |
      | exit 0 |

  Scenario: An unknown name fails
    * > dude gecko rm
      | no dude named gecko |
      | exit 1 |

  Scenario Outline: Rm refuses a set that is everybody and takes nothing out
    * > dude <words>
      | failed: set too wide |
      | exit 1 |
    * no claude call was made

    Examples:
      | words          |
      | ls rm          |
      | rm ls          |
      | ls rm 1        |
      | * rm           |
      | rm *           |
      | ls -*finch* rm |

  Scenario Outline: Restore refuses a set that is everybody and brings nothing back
    * > dude otter rm
      | removed: otter |
      | exit 0 |
    * > dude <words>
      | failed: set too wide |
      | exit 1 |
    * > dude ls otter
      | ~otter |

    Examples:
      | words           |
      | -rm ls          |
      | ls -rm          |
      | -rm *           |
      | * -rm           |
      | ls -*otter* -rm |
      | ls -color -rm    |
