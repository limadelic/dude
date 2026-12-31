@roster:ownhome
Feature: Rm moves the home of a dude it made to the scratch folder

  Scenario: The home of the dude goes to the scratch folder
    * > dude otter rm
      | removed: otter |
    * > cat $DUDE_SCRATCH/rm/7f1a2b70-4000-4000-8000-000000004000/home/CLAUDE.md
      | otter notes |
