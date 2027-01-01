Feature: A mv of a fork that stopped in the middle ends when it is typed again

  @roster:halfnotes
  Scenario: The first mv stopped after kat got the notes, so the same mv again ends it
    * > dude "otter ⑂ kit" mv kat
      | otter ⑂ kit is kat now |
    * > dude kat local
      | task: write the sheet |
