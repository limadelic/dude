@roster:paintold
Feature: Color takes the live job when old jobs share its session

  Scenario: Color paints the live job plum.wren, old jobs of the same session do not stop it
    * > dude idol plum.wren color blue
      """
      plum
        ~plum.wren
      """
    * > cat ~/.claude/jobs/5e7c0a10-0104-4000-8000-000000000104/state.json
      | blue |
    * > dude dom plum
      | plum.old |
