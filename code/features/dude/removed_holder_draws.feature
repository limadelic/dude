@roster:removedfree @bar_print
Feature: Reading the bar or the color of the dude does not rename a removed dude held by a live one

  Background:
    Given in the folder "fig"
    * the job "7f1a2b60" of session "7f1a2b60-3000-4000-8000-000000003000" has these keys
      | key  | value |
      | name | dude  |
    * > dude rm dude
      | removed: dude |
      | exit 0 |
    * the parked dude "dude" is in off.json at "fig" with id "7f1a2b60-3000-4000-8000-000000003000"
    * the claude job "9c2d3e4f" named "dude" with session "9c2d3e4f-3000-4000-8000-000000009000" is live
    * the job "9c2d3e4f" of session "9c2d3e4f-3000-4000-8000-000000009000" has these keys
      | key  | value |
      | name | dude  |
    * the transcript of session "9c2d3e4f-3000-4000-8000-000000009000" exists
    * the claude job "9c2d3e4f" runs in the folder "$HOME/fig"
    * a session named "dude" with id "9c2d3e4f-3000-4000-8000-000000009000"

  Scenario: The bar draws and renames nothing
    * the status line of dude runs
    * > dude bar
      | exit 0 |
    * the output is the status line of dude
    * the parked dude "dude" is in off.json at "fig" with id "7f1a2b60-3000-4000-8000-000000003000"
    * there is no roster row of "dude1"

  Scenario: dude color shows the color of the live holder and renames nothing
    * > dude color
      | exit 0 |
    * the parked dude "dude" is in off.json at "fig" with id "7f1a2b60-3000-4000-8000-000000003000"
    * there is no roster row of "dude1"
