@uninstall
Feature: gem uninstall takes out what dude wrote and keeps the rest

  Scenario: The user's own files stay byte for byte and the dude lines go
    Given a sample home with the user's own files
    And dude is installed
    And dude hooks on runs
    And the dude state files are there
    When gem uninstall runs
    Then the gem exits 0
    And the user's own files are the same
    And the sample settings.json is as it was
    And the dude state files are in the printed folder
    And the dude restart file stays

  Scenario: A dude status line and hooks from bar on and hooks on go
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    And dude bar on runs
    And dude hooks on runs
    And the dude state files are there
    When gem uninstall runs
    Then the gem exits 0
    And the sample settings.json is as it was
    And the dude state files are in the printed folder

  Scenario: A dude status line with no record stays and the last line says so
    Given the sample settings.json has a dude status line with no record
    And dude is installed
    And the dude state files are there
    When gem uninstall runs
    Then the gem exits 0
    And the sample settings.json is as it was
    And the stayed line includes "a dude status line in settings.json, edited or not recorded"

  Scenario: Two versions and one goes: nothing changes
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    And dude is also installed at 0.2.7
    And dude hooks on runs
    And dude bar on runs
    And the dude state files are there
    When the gem uninstall of 0.2.7 runs
    Then the gem exits 0
    And the sample home is as it was

  Scenario: A broken settings.json changes nothing and the uninstall works
    Given the sample settings.json is not valid JSON
    And dude is installed
    And the dude state files are there
    When gem uninstall runs
    Then the gem exits 0
    And the sample settings.json is as it was
    And the stayed line includes "not valid JSON"

  Scenario: A dude file that cannot move stays and is named
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    And the dude state files are there
    And the sample dude folder is not writable
    When gem uninstall runs
    Then the gem exits 0
    And the stayed line includes "cannot move"

  Scenario: A status.json with the reader's own keys stays and is named
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    And the dude state files are there
    And the sample status.json is the reader's own
    When gem uninstall runs
    Then the gem exits 0
    And the sample status.json stays
    And the stayed line includes "status.json (not written by dude)"

  Scenario: A path that git tracks stays
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    And the dude state files are there
    And the sample home is a git repo tracking status.json
    When gem uninstall runs
    Then the gem exits 0
    And the sample status.json stays

  Scenario: An edited dude hook line stays and the last line names it
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    And dude hooks on runs
    And the dude hook entry gets a timeout of 5
    When gem uninstall runs
    Then the gem exits 0
    And the settings.json still has a dude hook with a timeout of 5
    And the stayed line includes "dude hook lines in settings.json, edited or not recorded"
    And the stayed line includes "dude/settings.json"

  Scenario: The user's own settings.json.bak stays and the copy goes to the printed folder
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    And dude bar on runs
    And the sample settings.json.bak holds "mine"
    When gem uninstall runs
    Then the gem exits 0
    And the sample settings.json.bak still holds "mine"
    And the settings.json copy is in the printed folder

  Scenario: A read-only settings.json stays as it is and the last line says so
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    And dude bar on runs
    And the sample settings.json is read-only
    When gem uninstall runs
    Then the gem exits 0
    And the settings.json is as the uninstall found it
    And the stayed line includes "read-only"
    And the stayed line includes "dude/settings.json"
    And the dude settings record stays

  Scenario: A file that git cannot check stays and the last line names it
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    And the dude state files are there
    And git cannot run
    When gem uninstall runs
    Then the gem exits 0
    And the sample status.json stays
    And the stayed line includes "status.json"

  Scenario: Nothing of dude stays and the output says so
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    When gem uninstall runs
    Then the gem exits 0
    And the output says nothing of dude stayed

  Scenario: Whatever is left in the dude folder is named by its path
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    And dude bar on runs
    And the user has notes and off files in the dude folder
    When gem uninstall runs
    Then the gem exits 0
    And the stayed line includes "dude/notes.txt"
    And the stayed line includes "dude/off.json"
    And the output does not say nothing of dude stayed

  Scenario: A job folder in the dude off folder stays and is named once
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    And the dude off folder of job j1 has notes.txt
    When gem uninstall runs
    Then the gem exits 0
    And the sample dude off folder of job j1 is still there
    And the stayed line includes "dude/off/j1 (session files)"
    And the stayed line does not include "dude/off/j1/notes.txt"

  Scenario: Dude's bar files go and the reader's own bar file stays and is named
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    And dude has bar files of two sessions
    And the reader has a bar file in dude bars
    When gem uninstall runs
    Then the gem exits 0
    And the dude bar files are in the printed folder
    And the stayed line includes "dude/bars/mine.json"
    And the stayed line does not include "dude/bars/bar-one.json"

  Scenario: Only dude's bar files go and nothing of dude stays
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    And dude has bar files of two sessions
    When gem uninstall runs
    Then the gem exits 0
    And the dude bar files are in the printed folder
    And the output says nothing of dude stayed

  Scenario: A bars folder that cannot be read stays and the rest still goes
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    And dude has bar files of two sessions
    And the dude bars folder cannot be read
    When gem uninstall runs
    Then the gem exits 0
    And the stayed line includes "dude/bars (cannot read)"
    And the stayed line does not include "uninstall stopped"
