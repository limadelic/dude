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

  Rule: Update with no network names the site that it cannot reach

    @gem:offline
    Scenario: Update with no network names the site that it cannot reach
      * > dude update
        """
        cannot reach rubygems.org
        """
