@roster:figforks
Feature: Tcr
  Tcr is test and commit, or revert: it runs the test, commits the files when the test is green, and when it is red puts the code back and shows why.

  Rule: Tcr commits the green files and names them

    @tcr:green
    Scenario: Tcr commits the green files and names them
      * > dude tcr lib/walter.rb spec/walter_spec.rb
        | git add -- lib/walter.rb spec/walter_spec.rb                                      |
        | git commit -m TCR: walter.rb, walter_spec.rb -- lib/walter.rb spec/walter_spec.rb |

  Rule: When red, tcr shows why and puts the code back, and the test stays

    @tcr
    Scenario: When red, tcr shows why and puts the code back, and the test stays
      * > dude tcr walter_spec.rb walter.rb
        | 1 example, 1 failure      |
        | git checkout -- walter.rb |

  Rule: Tcr refuses in one line

    Scenario Outline: Tcr refuses in one line, for <words>
      * > dude <words>
        | <text> |

      Examples:
        | words             | text                                                  |
        | tcr               | TCR requires at least one file                        |
        | tcr notes.txt     | TCR only supports .rb, .ex, .exs, .cs, .ts, .js files |
        | tcr dew.rb dew.ex | TCR files must be the same platform                   |
