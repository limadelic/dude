@uninstall
Feature: gem uninstall takes out the dude homes, rows and links it made

  Background:
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """

  Scenario: A dude home made by dude new goes with its row and the roster
    Given dude is installed
    And a dude named ann is made as dude new makes one
    And claude lists no agents
    When gem uninstall runs
    And the dude home of ann is in the printed folder
    And the sample roster is gone
    And the output says nothing of dude stayed

  Scenario: A dom made by dude new goes with its dudes, its links and its row
    Given dude is installed
    And a dude named ann is made as dude new makes one
    And a dom named team is made as dude new makes one
    And claude lists no agents
    When gem uninstall runs
    And the dude home of ann is in the printed folder
    And the dom links of team are in the printed folder
    And the dom folder is gone
    And the sample roster is gone
    And the output says nothing of dude stayed

  Scenario: A fork of a dom goes with its link and its row
    Given dude is installed
    And a dude named ann is made as dude new makes one
    And a dom named team is made as dude new makes one
    And the dom team has a fork named fast
    And claude lists no agents
    When gem uninstall runs
    And the dom links of team are in the printed folder
    And the link of the fork fast is in the printed folder
    And the dom folder is gone
    And the sample roster is gone
    And the output says nothing of dude stayed

  Scenario: A hand-made link to a dude that goes stays and is named
    Given dude is installed
    And a dude named ann is made as dude new makes one
    And a dom link points to the dude home of ann
    And claude lists no agents
    When gem uninstall runs
    And the dude home of ann is in the printed folder
    And the dom link to ann is still there
    And the stayed line includes "dom/ann (points to a gone dude home)"

  Scenario: A dom with a dude that stays is left whole
    Given dude is installed
    And a dude named ann is made as dude new makes one
    And a dude named bob with notes is made
    And a dom named team is made as dude new makes one
    And claude lists no agents
    When gem uninstall runs
    And the dude home of ann is in the printed folder
    And the dude home of bob is still in the sample home
    And the dom links of team are still in dom
    And the sample roster has only the row of bob
    And the stayed line includes "dom/team (its dudes stay)"
    And the stayed line includes "dom/team  🐶 (its dudes stay)"

  Scenario: A dude home with the user's own file stays and is named
    Given dude is installed
    And a dude named ann is made as dude new makes one
    And the user has notes in the dude home of ann
    And claude lists no agents
    When gem uninstall runs
    And the dude home of ann is still in the sample home
    And the notes of ann are still in the sample home
    And the stayed line includes "dudes/ann (has your own text)"

  Scenario: A link in dom to another place stays
    Given dude is installed
    And a dude named ann is made as dude new makes one
    And a dom link points to elsewhere
    And claude lists no agents
    When gem uninstall runs
    And the dom link to elsewhere is still there
    And the output says nothing of dude stayed

  Scenario: A running dude stays with its row and the roster
    Given dude is installed
    And a dude named ann is made as dude new makes one
    And claude lists a running dude named ann
    When gem uninstall runs
    And the dude home of ann is still in the sample home
    And the sample roster is still there
    And the stayed line includes "runs now"

  Scenario: A silos home stays and is named
    Given dude is installed
    And a silos home named ann with a roster row
    And claude lists no agents
    When gem uninstall runs
    And the silos home of ann is still there
    And the stayed line includes ".claude/silos/ann"

  Scenario: A user folder in the dudes folder stays and is named
    Given dude is installed
    And a dude named ann is made as dude new makes one
    And a user folder named mine is in the dudes folder
    And claude lists no agents
    When gem uninstall runs
    And the user folder mine is still there
    And the stayed line includes "dudes/mine"

  Scenario: claude that exits non-zero keeps every dude home
    Given dude is installed
    And a dude named ann is made as dude new makes one
    And claude fails to list agents
    When gem uninstall runs
    And the dude home of ann is still in the sample home
    And the stayed line includes "claude agents cannot run"
