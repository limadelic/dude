@roster:ownshared
Feature: Bring back a removed dude whose kept files are gone

  Scenario: A restart that empties the scratch folder forgets the dude
    * > dude otter rm
      | removed: otter |
    * > mv $DUDE_SCRATCH/rm $DUDE_SCRATCH/gone
    * > dude -rm otter
      | no dude named otter |
    * > dude new otter
      | made: otter |
