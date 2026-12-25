@uninstall
Feature: gem uninstall takes out what dude wrote and keeps the rest

  Scenario: The user's own files stay byte for byte and the dude lines go
    Given a sample home with the user's own files
    And dude is installed
    And dude hooks on runs
    And the dude state files are there
    When gem uninstall runs
    And the user's own files are the same
    And the sample settings.json is as it was
    And the dude state files are in the printed folder
    And the dude restart file stays

  Scenario: A dude status line with no record stays and the last line says so
    Given the sample settings.json has a dude status line with no record
    And dude is installed
    And the dude state files are there
    When gem uninstall runs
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
    And the sample home is as it was

  Scenario: A broken settings.json changes nothing and the uninstall works
    Given the sample settings.json is not valid JSON
    And dude is installed
    And the dude state files are there
    When gem uninstall runs
    And the sample settings.json is as it was
    And the stayed line includes "not valid JSON"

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
    And the settings.json still has a dude hook with a timeout of 5
    And the stayed line includes "dude hook lines in settings.json, edited or not recorded"
    And the stayed line includes "dude/settings.json"

  Scenario: Nothing of dude stays and the output says so
    Given the sample settings.json is:
      """
      {
        "theme": "dark"
      }
      """
    And dude is installed
    When gem uninstall runs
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
    And the stayed line includes "dude/notes.txt"
    And the stayed line includes "dude/off.json"
    And the output does not say nothing of dude stayed

  Scenario: Dude's bar files go and the user's own bar file stays and is named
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
    And the dude bar files are in the printed folder
    And the stayed line includes "dude/bars/mine.json"
    And the stayed line does not include "dude/bars/bar-one.json"
