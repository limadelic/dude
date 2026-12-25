@roster:byname
Feature: A color with no name acts on the dude named dude

  Scenario Outline: In a shell with no dude named dude, color says so and paints nothing
    * > dude <sentence>
      | no dude named dude |  |
      | exit 1 |  |
    Examples:
      | sentence     |
      | color        |
      | color orange |

  Scenario: In a shell, color with a color paints the dude named dude
    * the job "7f1a2b3c" of session "7f1a2b3c-0501-4000-8000-000000000501" has these keys
      | key  | value |
      | name | dude  |
    * the roster also has the dude "dude" in dom "elm" with id "7f1a2b3c-0501-4000-8000-000000000501"
    * the sessions are saved
    * > dude color orange
      | exit 0 |  |
    * only the color of job "dude" changed to "orange"

  Scenario: In a shell, color with no color shows the color of the dude named dude
    * the job "7f1a2b3c" of session "7f1a2b3c-0501-4000-8000-000000000501" has these keys
      | key  | value |
      | name | dude  |
    * the roster also has the dude "dude" in dom "elm" with id "7f1a2b3c-0501-4000-8000-000000000501"
    * > dude color
      | default | default |
      | exit 0 |  |

  Scenario: In a shell, color paints a dude made by hand with no roster row
    * the job "7f1a2b50" of session "7f1a2b50-0601-4000-8000-000000000601" has these keys
      | key  | value |
      | name | dude  |
    * the claude job "7f1a2b50" named "dude" with session "7f1a2b50-0601-4000-8000-000000000601" is live
    * the sessions are saved
    * > dude color orange
      | exit 0 |  |
    * only the color of job "dude" changed to "orange"

  Scenario: In a session, color with a color still paints the caller's own job
    * the job "7f1a2b3c" of session "7f1a2b3c-0501-4000-8000-000000000501" has these keys
      | key  | value |
      | name | wren  |
    * I am wren
    * the sessions are saved
    * > dude color orange
      | exit 0 |  |
    * only the color of job "wren" changed to "orange"
