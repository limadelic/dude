@roster:figforks
Feature: Tcr
  Tcr commits the green files, and shows why when a test is red.

  Rule: Tcr commits green files under their names

    @tcr:green
    Scenario: Tcr commits green files under their names
      * > dude tcr lib/walter.rb spec/walter_spec.rb
        | git add -- lib/walter.rb spec/walter_spec.rb                                      |
        | git commit -m TCR: walter.rb, walter_spec.rb -- lib/walter.rb spec/walter_spec.rb |

  Rule: Tcr shows why it is red, and the test stays

    @tcr
    Scenario: Tcr shows why it is red, and the test stays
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
