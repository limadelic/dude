@roster:paintold
Feature: Color takes the live job when old jobs share its session

  Scenario: Color paints plum.wren blue; the stopped and working plum.old jobs stay the same
    The stopped plum.old job is the file 0ld0ld00, the working plum.old job is the file 0ld0ld01.
    The row of dude dom plum proves the old plum.old jobs stay listed beside plum.wren.
    * > cp ~/.claude/jobs/0ld0ld00/state.json ~/stopped
    * > cp ~/.claude/jobs/0ld0ld01/state.json ~/working
    * > dude idol plum.wren color blue
      """
      plum
        ~plum.wren
      """
    * > cat ~/.claude/jobs/5e7c0a10-0104-4000-8000-000000000104/state.json
      | blue |
    * > diff -s ~/stopped ~/.claude/jobs/0ld0ld00/state.json
      | are identical |
    * > diff -s ~/working ~/.claude/jobs/0ld0ld01/state.json
      | are identical |
    * > dude dom plum
      | plum.old |
