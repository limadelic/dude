@roster:figforks
Feature: Update
  Dude update brings the newest version of dude.

  Rule: Update brings the newest version

    @gem:newer
    Scenario: A new version comes
      * > dude update
        """
        0.2.6 → 0.2.7
        """

    @gem:newest
    Scenario: Dude has the newest version already
      * > dude update
        """
        0.2.7 is the newest
        """

  Rule: With no network the update says why

    @gem:offline
    Scenario: With no network the update says why
      * > dude update
        """
        cannot reach rubygems.org
        """
