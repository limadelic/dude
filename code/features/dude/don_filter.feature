@roster:donnagged
Feature: Dude don filter

  Scenario: A don filter keeps the don that has a nag and drops the other nags
    * > dude nags don bay
      | 1  bay.reed |

  Scenario: An unknown dom in the chain is an error
    * > dude nags don nobody
      | failed: unknown dom: nobody |
