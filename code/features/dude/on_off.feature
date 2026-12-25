@roster:switched
Feature: On and off start and stop dudes

  Scenario: Off stops the dude, and it stays in its dom
    * > dude otter off
      | off: otter |
      | exit 0 |
    * > dude dom plum
      | otter |
    * > dude otter off
      | otter is off already |
      | exit 0 |

  Scenario: Off keeps the dude plain in the dudes list
    * > dude otter off
      | off: otter |
      | exit 0 |
    * > dude ls otter
      | otter |
      | (~otter) |
      | exit 0 |

  Scenario: On starts a dude that is off
    * > dude wren on
      | on: wren |
      | exit 0 |
    * > dude wren on
      | wren is on already |
      | exit 0 |

  Scenario: On brings back a dude that has no job
    * > dude finch on
      | on: finch |
      | exit 0 |

  Scenario: Off and on take each dude of the set
    * > dude dom elm off
      | off: elm.fern |
      | off: elm.reed |
      | (otter) |
      | exit 0 |
    * > dude on dom elm
      | on: elm.fern |
      | on: elm.reed |
      | exit 0 |

  Scenario: Off does not stop a busy dude
    * > dude heron off
      | failed: heron: busy |
      | exit 1 |
    * the off.json has no dude "heron"
    * no claude call was made

  Scenario: Off does not stop a dude whose sub still runs
    Given the job of session "7f1a2b20-2000-4000-8000-000000002001" has these in flight kinds
      | local_agent |
    * > dude otter off
      | failed: otter: busy |
      | exit 1 |
    * the off.json has no dude "otter"
    * no claude call was made

  Scenario: Off of a set takes the idle dude and not the busy one
    Given the claude job "7f1a2b25" is busy
    * > dude dom elm off
      | failed: elm.fern: busy |
      | off: elm.reed |
      | (off: elm.fern) |
      | exit 1 |
    * these claude calls were made
      | stop 7f1a2b26 |
      | rm 7f1a2b26 |

  Scenario: On gives back the flags that the dude had
    Given the job of session "7f1a2b21-2000-4000-8000-000000002002" has these respawn flags
      | --name | heron | --add-dir | /plum/heron | --model | opus |
    And the claude job "7f1a2b21" is idle
    * > dude heron off
      | off: heron |
      | exit 0 |
    * > dude heron on
      | on: heron |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b21 |
      | rm 7f1a2b21 |
      | --bg --name heron --resume 7f1a2b21-2000-4000-8000-000000002002 --add-dir /plum/heron --model opus |

  Scenario: Off stops the dude and removes its job
    * > dude otter off
      | off: otter |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b20 |
      | rm 7f1a2b20 |

  Scenario: On after off resumes the same session
    * > dude otter off
      | off: otter |
      | exit 0 |
    * > dude otter on
      | on: otter |
      | exit 0 |
    * these claude calls were made
      | stop 7f1a2b20 |
      | rm 7f1a2b20 |
      | --bg --name otter --resume 7f1a2b20-2000-4000-8000-000000002001 |

  Scenario: A dude that does not stop fails, and the others stop
    * > dude gull otter off
      | failed: | gull |
      | off: | otter |
    * > dude otter off
      | otter is off already |

  Scenario: Off on a stopped dude only removes its job, and on resumes it
    * > dude tern off
      | off: tern |
      | exit 0 |
    * these claude calls were made
      | rm 7f1a2b29 |

  Scenario: An unknown name fails
    * > dude gecko off
      | no dude named gecko |
      | exit 1 |

  Scenario: Off with no set stops nothing
    * > dude off
      | no dude named dude |  |
      | exit 1 |  |
    * > dude otter on
      | otter is on already |

  Scenario: On after off brings back each dude that the dom shows, and leaves out a fork that is gone
    * > dude dom oak off
      | off: jay |
      | off: jay ⑂ mist |
      | (dusk) |
      | exit 0 |
    * > dude dom oak
      | jay ⑂ mist |
      | (dusk) |
    * > dude dom oak on
      | on: jay |
      | on: jay ⑂ mist |
      | (dusk) |
      | exit 0 |

  Scenario: On of forks starts a gone fork and skips a live one
    * > dude forks on
      | on: | jay ⑂ dusk |
      | jay ⑂ mist | is on already |
    * these claude calls were made
      | --bg --resume 7f1a2b2c-2000-4000-8000-000000002012 |

  Scenario: A set where one dude has no transcript fails that dude and still wakes the other
    Given the transcript of session "7f1a2b27-2000-4000-8000-000000002008" is gone
    * > dude dom oak off
      | off: jay |
      | off: jay ⑂ mist |
      | (dusk) |
      | exit 0 |
    * > dude dom oak on
      | failed: jay: no transcript 7f1a2b27-2000-4000-8000-000000002008 |
      | on: jay ⑂ mist |
      | (dusk) |
      | exit 1 |

  Scenario: A set of dudes that are on already launches nothing and waits for nothing
    * > dude dom oak on
      | jay is on already |
      | jay ⑂ mist is on already |
      | exit 0 |
    * no claude call was made

  Scenario: An old home in silos and a new home in dudes take each command the same way
    Given in the folder "plum/.claude/silos/otter"
    * the file "CLAUDE.local.md" is in the folder
    * > dude new robin
      | made: robin |
      | exit 0 |
    * > dude local <<< '{"session_id":"7f1a2b20-2000-4000-8000-000000002001","cwd":"'$HOME'/plum/.claude/silos/otter","hook_event_name":"UserPromptSubmit"}'
      | Your local: | plum/.claude/silos/otter/CLAUDE.local.md |
    * the exit is 0
    * > dude local <<< '{"session_id":"1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d","cwd":"'$HOME'/plum/.claude/dudes/robin","hook_event_name":"UserPromptSubmit"}'
      | Your local: | plum/.claude/dudes/robin/CLAUDE.local.md |
    * the exit is 0
    * > dude recap <<< '{"session_id":"7f1a2b20-2000-4000-8000-000000002001","cwd":"'$HOME'/plum/.claude/silos/otter","hook_event_name":"SessionStart","source":"compact"}'
      | Your local: | plum/.claude/silos/otter/CLAUDE.local.md |
    * the exit is 0
    * > dude recap <<< '{"session_id":"1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d","cwd":"'$HOME'/plum/.claude/dudes/robin","hook_event_name":"SessionStart","source":"compact"}'
      | Your local: | plum/.claude/dudes/robin/CLAUDE.local.md |
    * the exit is 0
    * > dude otter off
      | off: otter |
      | exit 0 |
    * > dude otter on
      | on: otter |
      | exit 0 |
    * > dude robin off
      | off: robin |
      | exit 0 |
    * > dude robin on
      | on: robin |
      | exit 0 |
    * > dude robin mv lark
      | robin is lark now |
      | exit 0 |
    * > dude lark rm
      | removed: lark |
      | exit 0 |
    * > dude otter mv fern
      | otter is fern now |
      | exit 0 |
    * in the folder "plum"
    * > dude fern rm
      | removed: fern |
      | exit 0 |

  Scenario Outline: On and off refuse a set that is everybody and move nothing
    * > dude <words>
      | failed: set too wide |
      | exit 1 |
    * no claude call was made

    Examples:
      | words     |
      | on *      |
      | on *?     |
      | off ?*    |
      | on -forks |
      | off *     |
      | ls on *   |

  Scenario Outline: Ls only lists, on and off with it print the usage
    * > dude <words>
      | Usage: dude FILTERS [COMMAND] |
      | exit 1 |
    * no claude call was made

    Examples:
      | words          |
      | ls on          |
      | ls off         |
      | on ls          |
      | off ls         |
      | on ls ls       |
      | on ls -*finch* |
      | off ls -forks  |
      | ls -color off  |
      | ls forks off   |
      | ls nags off    |
      | -ls on         |

  Scenario: On with no set launches nothing when there is no dude named dude
    * > dude on
      | no dude named dude |
      | exit 1 |
    * no claude call was made
