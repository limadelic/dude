Feature: A mv of a fork that stopped in the middle ends when it is typed again

  @roster:halfnotes
  Scenario: Stopped with the notes at the new name, the row at the old one
    * > dude "otter ⑂ kit" mv kat
      | otter ⑂ kit is kat now |
    * > dude kat local
      | task: write the sheet |
