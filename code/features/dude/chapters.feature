@uninstall
Feature: each chapter puts its piece in and the uninstall takes it out

  Background:
    Given a sample home with the reader's rules
    And the stand-in claude
    When the gem install runs
    Then only the gem went in

  Scenario: Bootstrap puts in a dude
    When the shell runs these in order, each prints
      | dude new | made: dude |
    Then the setup has "dude/roster.json"
    When the shell runs these in order, each prints
      | dude off | off: dude |
    And gem uninstall runs
    Then only the reader's files are left

  Scenario: Bar puts in the bar
    When the shell runs these in order, each prints
      | dude bar on | bar is on |
      | dude bar models off | models is off |
    Then the settings.json has "statusLine"
    When gem uninstall runs
    Then only the reader's files are left

  Scenario: Rules puts in nothing: the rules are the reader's
    When the shell runs dude global shortcuts
    Then the output is:
      """
      # Shortcuts

      - tldr: say it again in one line
      """
    When the shell runs dude eli global
    Then the command exit code is 0
    And only the reader's files are left
    When gem uninstall runs
    Then only the reader's files are left

  Scenario: Abide puts in the hooks
    When the shell runs these in order, each prints
      | dude hooks on | hooks are on |
    Then the settings.json has "hooks"
    When gem uninstall runs
    Then only the reader's files are left
