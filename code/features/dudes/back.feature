Feature: Back
  A removed dude leaves the list, and its name is free for another dude.
  -rm or on brings it back.

  @roster:switched
  Rule: On brings back a removed dude, as -rm does

    @roster:listed @off:listed
    Scenario: On brings back a removed dude, as -rm does
      The dude was removed before.
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """
      * > dude on
        | back: dude |
      * > dude ls
        """
          1  dude
        """

    @roster:listed @off:listed
    Scenario: On by the removed dude's own name brings it back the same way
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """
      * > dude dude on
        | back: dude |
      * > dude ls
        """
          1  dude
        """

  @roster:switched
  Rule: On turns on the new dude, not its removed twin

    @roster:empty
    Scenario: On turns on the new dude when the old one is removed
      * > dude new api
        | made: api |
      * > dude api rm
        | removed: api |
      * > dude new api
        | made: api |
      * > dude api off
        | off: api |
      * > dude api on
        | on: api |

  Rule: Rm frees the name, and new takes it

    @roster:removedfree @claude:trusts_fig
    Scenario: Rm dude, then new makes dude
      * > cd ~/fig
      * > dude rm dude
        | removed: dude |
      * > dude new
        | made: dude |
      * > dude ls
        | dude |
      * > cat ~/fig/.claude/dudes/dude/CLAUDE.md
        """
        You are dude.
        """

    @roster:ownhome
    Scenario: A new dude can take the name of the removed one
      * > cd ~/fig
      * > dude otter new fork kit
        | made: otter ⑂ kit |
      * > dude otter rm
        | removed: otter |
      * > dude new otter
        """
        made: otter
        """

  Rule: A fork of the removed dude goes with it to dude1

    @roster:removedfree @claude:trusts_fig
    Scenario: A fork of a removed dude moves to dude1
      * > cd ~/fig
      * > dude rm dude
        | removed: dude |
      * > dude new
        """
        made: dude
        """
      * > dude forks
        | dude ⑂ feat |

  Rule: -rm gives the removed dude the first free name

    @roster:removedfree @claude:trusts_fig
    Scenario: -rm dude right after rm brings the dude back as dude
      * > dude rm dude
        | removed: dude |
      * > dude -rm dude
        | back: dude |
      * > cat ~/fig/.claude/dudes/dude/CLAUDE.md
        """
        You are dude.
        """

    @roster:removedfree @claude:trusts_fig
    Scenario: Rm, then new keeps the name dude, and -rm dude brings the removed one back as dude1
      * > cd ~/fig
      * > dude rm dude
        | removed: dude |
      * > dude new
        | made: dude |
      * > dude -rm dude
        | back: dude1 |
      * > cat ~/fig/.claude/dudes/dude/CLAUDE.md
        """
        You are dude.
        """

    @roster:oldremoved @claude:trusts_fig
    Scenario: Rm, then new prints only made, and -rm dude leaves the old removed dude1 alone
      * > cd ~/fig
      * > dude rm dude
        | removed: dude |
      * > dude new
        """
        made: dude
        """
      * > dude -rm dude
        | back: dude2 |
      * > cat ~/fig/.claude/dudes/dude1/CLAUDE.md
        """
        You are dude1.
        """
      * > cat ~/fig/.claude/dudes/dude2/CLAUDE.md
        """
        You are dude.
        """

    @roster:oldsilos @claude:trusts_fig
    Scenario: Rm, then new prints only made, and -rm dude brings the removed dude back as dude2
      * > cd ~/fig
      * > dude ls
        """
          1  dude
        """
      * > dude rm dude
        | removed: dude |
      * > dude new
        """
        made: dude
        """
      * > dude ls
        """
          1  dude
        """
      * > dude -rm dude
        | back: dude2 |
      * > cat ~/fig/.claude/dudes/dude/CLAUDE.md
        """
        You are dude.
        """

  Rule: -rm takes the last of two removed dudes of one name

    @roster:tworemoved
    Scenario: -rm takes the last removed dude and leaves the other removed
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "dude1": {
            "id": "7f1a2b62-3000-4000-8000-000000003002",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude1",
            "removed": true,
            "was": "dude"
          },
          "dude2": {
            "id": "7f1a2b63-3000-4000-8000-000000003003",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude2",
            "removed": true,
            "was": "dude"
          }
        }
        """
      * > dude -rm dude
        """
        back: dude2
        """
      * > dude ls
        """
          1  dude2
        """
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "dude1": {
            "id": "7f1a2b62-3000-4000-8000-000000003002",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude1",
            "removed": true,
            "was": "dude"
          },
          "dude2": {
            "id": "7f1a2b63-3000-4000-8000-000000003003",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude2"
          }
        }
        """
      * > dude dude1 off
        | dude1 is removed, bring it back with: dude dude1 on |

  Rule: A live dude takes the name from a removed one

    @claude:trusts_fig @roster:removedlive
    Scenario: A live session renamed to dude takes the name
      * > dude -rm dude
        """
        dude is dude1 now
        back: dude1
        """

  Rule: A live dude with the name of a removed one gets a new name

    @claude:trusts_fig @roster:removedmv
    Scenario: A live dude with the name of a removed one gets a new name
      * > dude dude mv quill
        """
        dude is dude2 now
        dude is quill now
        """
      * > dude ls
        """
          1  quill
        """

  Rule: A command to the live dude keeps the other one removed

    @roster:removedmv
    Scenario: Color paints the live dude, the other one stays removed
      * > cd ~/fig
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "dude": {
            "id": "7f1a2b60-3000-4000-8000-000000003000",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude",
            "removed": true
          }
        }
        """
      * > dude dude color red
        """
        dude is dude2 now
          dude
        """
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "dude2": {
            "id": "7f1a2b60-3000-4000-8000-000000003000",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude2",
            "removed": true,
            "was": "dude"
          }
        }
        """
      * > dude dude2 off
        | dude2 is removed, bring it back with: dude dude2 on |

    @roster:removedmv
    Scenario: Off stops the live dude, the other one stays removed
      * > cd ~/fig
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "dude": {
            "id": "7f1a2b60-3000-4000-8000-000000003000",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude",
            "removed": true
          }
        }
        """
      * > dude dude off
        """
        dude is dude2 now
        off: dude
        """
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "dude2": {
            "id": "7f1a2b60-3000-4000-8000-000000003000",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude2",
            "removed": true,
            "was": "dude"
          },
          "dude": {
            "id": "7f1a2b61-3000-4000-8000-000000003001",
            "type": "solo"
          }
        }
        """
      * > dude dude on
        | on: dude |
      * > dude dude2 off
        | dude2 is removed, bring it back with: dude dude2 on |

    @roster:removedmv
    Scenario: A message goes to the live dude, not the removed one
      * > cd ~/fig
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "dude": {
            "id": "7f1a2b60-3000-4000-8000-000000003000",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude",
            "removed": true
          }
        }
        """
      * > dude dude hi there
        """
        dude is dude2 now
        “hi there” → sent to dude
        """
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "dude2": {
            "id": "7f1a2b60-3000-4000-8000-000000003000",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude2",
            "removed": true,
            "was": "dude"
          }
        }
        """
      * > dude dude2 off
        | dude2 is removed, bring it back with: dude dude2 on |

    @roster:removedmv
    Scenario: A fork of the live dude fails, the other stays removed
      * > cd ~/fig
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "dude": {
            "id": "7f1a2b60-3000-4000-8000-000000003000",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude",
            "removed": true
          }
        }
        """
      * > dude dude new fork feat
        """
          dude
        dude is dude2 now
        dude ⑂ feat: no folder
        """
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "dude2": {
            "id": "7f1a2b60-3000-4000-8000-000000003000",
            "type": "solo",
            "home": "~/fig/.claude/dudes/dude2",
            "removed": true,
            "was": "dude"
          }
        }
        """
      * > dude dude2 off
        | dude2 is removed, bring it back with: dude dude2 on |

  Rule: A command to a removed dude is refused, its job runs or not

    @roster:ownlive
    Scenario Outline: Its own job works, and a command to the removed dude is refused
      * > cd ~/fig
      * > dude dude
        | ok state: busy |
      * > dude dude <command>
        """
        dude is removed, bring it back with: dude dude on
        """

      Examples:
        | command   |
        | off       |
        | hi there  |
        | color red |
        | mv dude5  |

    @roster:ownstop
    Scenario Outline: Its own job is stopped, and a command to the removed dude is refused
      * > cd ~/fig
      * > dude dude
        | ok state: stopped |
      * > dude dude <command>
        """
        dude is removed, bring it back with: dude dude on
        """

      Examples:
        | command   |
        | off       |
        | hi there  |
        | color red |
        | mv dude5  |

  Rule: The fork of a removed dude keeps its old rules

    @roster:removedfree @claude:trusts_fig
    Scenario: Rm dude keeps the rules of its fork in forks, and new prints only made
      The fork dude ⑂ feat has the id 7f1a2b62-3000-4000-8000-000000003002 in the removedfree roster, and its rules are kept in the forks folder under that id.
      * > cd ~/fig
      * > dude rm dude
        | removed: dude |
      * > cat ~/.claude/dude/forks/7f1a2b62-3000-4000-8000-000000003002/CLAUDE.md
        """
        You are dude.
        """
      * > dude new
        """
        made: dude
        """

    @roster:removedfree @claude:trusts_fig
    Scenario: The fork of a removed dude prints the old rules, with no label
      * > cd ~/fig
      * > dude rm dude
        | removed: dude |
      * > dude new
        """
        made: dude
        """
      * > dude home_file ~/fig/.claude/dudes/dude/CLAUDE.md < ~/removed.json
        """
        You are dude.
        """

  Rule: Mv of a live dude gives its removed twin a 1

    @roster:walters
    Scenario: The live walter gets a new name and the removed one is walter1
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "walter": {
            "id": "7f1a2b70-3000-4000-8000-000000003010",
            "type": "solo",
            "removed": true
          }
        }
        """
      * > dude walter mv sage
        """
        walter is walter1 now
        walter is sage now
        """
      * > dude ls
        """
        ❔ no dom
          1  sage
        """
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "walter1": {
            "id": "7f1a2b70-3000-4000-8000-000000003010",
            "type": "solo",
            "removed": true,
            "was": "walter"
          }
        }
        """
      * > dude walter1 off
        | walter1 is removed, bring it back with: dude walter1 on |

    @roster:walters
    Scenario: The live walter moves to plum and the removed one is walter1
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "walter": {
            "id": "7f1a2b70-3000-4000-8000-000000003010",
            "type": "solo",
            "removed": true
          }
        }
        """
      * > dude walter mv dom plum
        """
        walter is walter1 now
        moved walter: no dom → ~/dom/plum  🎳
        """
      * > dude ls
        | walter |
      * > jq . ~/.claude/jobs/7f1a2b71/state.json
        | "name": "walter" |
        | "cwd": "~/dom/plum  🎳" |
        | "originCwd": "~/dom/plum  🎳" |
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "walter1": {
            "id": "7f1a2b70-3000-4000-8000-000000003010",
            "type": "solo",
            "removed": true,
            "was": "walter"
          }
        }
        """
      * > dude walter1 off
        | walter1 is removed, bring it back with: dude walter1 on |

  Rule: The removed twin keeps its job and its fork

    @roster:waltersfork
    Scenario: A new name leaves the removed walter1 its fork
      * > jq .name ~/.claude/jobs/7f1a2b70/state.json
        """
        "walter"
        """
      * > jq .name ~/.claude/jobs/7f1a2b72/state.json
        """
        "walter ⑂ dew"
        """
      * > jq .name ~/.claude/jobs/7f1a2b71/state.json
        """
        "walter"
        """
      * > dude walter mv sage
        """
        walter is walter1 now
        walter ⑂ dew is walter1 ⑂ dew now
        walter is sage now
        """
      * > jq .name ~/.claude/jobs/7f1a2b70/state.json
        """
        "walter1"
        """
      * > jq .name ~/.claude/jobs/7f1a2b72/state.json
        """
        "walter1 ⑂ dew"
        """
      * > jq .name ~/.claude/jobs/7f1a2b71/state.json
        """
        "sage"
        """
      * > dude walter1 off
        | walter1 is removed, bring it back with: dude walter1 on |
      * > dude walter1 ⑂ dew off
        | off: walter1 ⑂ dew |
      * > dude ls
        | sage |

    @roster:waltersfork
    Scenario: Mv to a dom leaves the removed walter1 its fork
      * > jq .name ~/.claude/jobs/7f1a2b70/state.json
        """
        "walter"
        """
      * > jq .name ~/.claude/jobs/7f1a2b72/state.json
        """
        "walter ⑂ dew"
        """
      * > jq .name ~/.claude/jobs/7f1a2b71/state.json
        """
        "walter"
        """
      * > dude walter mv dom plum
        """
        walter is walter1 now
        walter ⑂ dew is walter1 ⑂ dew now
        moved walter: no dom → ~/dom/plum  🎳
        """
      * > jq .name ~/.claude/jobs/7f1a2b70/state.json
        """
        "walter1"
        """
      * > jq .name ~/.claude/jobs/7f1a2b72/state.json
        """
        "walter1 ⑂ dew"
        """
      * > jq .name ~/.claude/jobs/7f1a2b71/state.json
        """
        "walter"
        """
      * > dude walter1 off
        | walter1 is removed, bring it back with: dude walter1 on |
      * > dude walter1 ⑂ dew off
        | off: walter1 ⑂ dew |
      * > dude ls
        | walter |

    @roster:waltersfork
    Scenario: The fork of the removed walter stays with walter1
      * > dude walter mv sage dom plum
        """
        walter is walter1 now
        walter ⑂ dew is walter1 ⑂ dew now
        walter is sage now
        moved sage: no dom → ~/dom/plum  🎳
        """
      * > dude ls
        | sage |
      * > jq . ~/.claude/jobs/7f1a2b71/state.json
        | "name": "sage" |
        | "cwd": "~/dom/plum  🎳" |
        | "originCwd": "~/dom/plum  🎳" |
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "walter1 ⑂ dew": {
            "id": "7f1a2b72-3000-4000-8000-000000003012",
            "type": "solo",
            "fork": "dew",
            "parent": "walter1"
          },
          "walter1": {
            "id": "7f1a2b70-3000-4000-8000-000000003010",
            "type": "solo",
            "removed": true,
            "was": "walter"
          }
        }
        """
      * > dude walter1 off
        | walter1 is removed, bring it back with: dude walter1 on |

  Rule: -rm of a live dude or fork says it is on already

    @roster:retired
    Scenario: Rm of a live fork by its short name says it is on already
      * > dude dew -rm
        | heron ⑂ dew is on already |

    @roster:alone
    Scenario: -rm of a live dude says it is on already
      * > dude -rm
        | dude is on already |

    @roster:alone
    Scenario: -rm of a live dude by name says it is on already
      * > dude dude -rm
        | dude is on already |

  Rule: -rm says so when it can not bring the dude back

    @roster:pipless
    Scenario: -rm of a removed dude with no session says so and keeps it removed
      * > dude pip -rm
        """
        pip has no session to bring back
        """
      * > dude ls
        """
        no dudes yet, start with: dude yolo
        """

    @roster:pipless
    Scenario: -rm of a live dude that was removed says it is on already
      * > dude new pip
        | made: pip |
      * > dude pip -rm
        | pip is on already |

    @roster:pipless
    Scenario: -rm of an off dude that was removed says it is off
      * > dude new pip
        | made: pip |
      * > dude pip off
        | off: pip |
      * > dude pip -rm
        | pip is off |
      * > dude ls
        | pip |

  Rule: -rm of a dude that does not come up keeps it removed

    @roster:retired @claude:stuck
    Scenario: -rm of a dude that does not come up leaves it removed
      * > dude otter rm
        | removed: otter |
      * > dude otter -rm
        | otter: not live after 60 s, state no session |
      * > dude ls otter
        """
        🎳 plum
          otter
        """

  Rule: A fork of a removed dude is refused

    @roster:removedmv
    Scenario: A fork of a removed dude is refused, not sent
      * > cd ~/fig
      * > dude "dude2 ⑂ nope" hello there
        | no dude named dude2 ⑂ nope |
      * > dude "dude2 ⑂ nope" on
        | no dude named dude2 ⑂ nope |

  Rule: The name of the removed twin is refused

    @roster:waltersfork
    Scenario: The live walter cannot move to the name of the removed walter
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "walter": {
            "id": "7f1a2b70-3000-4000-8000-000000003010",
            "type": "solo",
            "removed": true
          },
          "walter ⑂ dew": {
            "id": "7f1a2b72-3000-4000-8000-000000003012",
            "type": "solo",
            "fork": "dew",
            "parent": "walter"
          }
        }
        """
      * > jq .doms.plum ~/.claude/dude/roster.json
        """
        {
          "label": "~/dom/plum  🎳",
          "path": "~/plum"
        }
        """
      * > dude walter mv walter1 dom plum
        """
        walter1 is there already
        """
      * > dude ls
        """
        ❔ no dom
          1  walter
          2  walter ⑂ dew
        """
      * > jq .dudes ~/.claude/dude/roster.json
        """
        {
          "walter": {
            "id": "7f1a2b70-3000-4000-8000-000000003010",
            "type": "solo",
            "removed": true
          },
          "walter ⑂ dew": {
            "id": "7f1a2b72-3000-4000-8000-000000003012",
            "type": "solo",
            "fork": "dew",
            "parent": "walter"
          }
        }
        """
      * > jq .name ~/.claude/jobs/7f1a2b70/state.json
        """
        "walter"
        """
      * > jq .name ~/.claude/jobs/7f1a2b71/state.json
        """
        "walter"
        """
      * > jq .name ~/.claude/jobs/7f1a2b72/state.json
        """
        "walter ⑂ dew"
        """
