@roster:figforks
Feature: Tcr says why it cannot run

  Scenario Outline: Tcr refuses in one line, for <words>
    * > dude <words>
      | failed: <text> |

    Examples:
      | words             | text                                                  |
      | tcr               | TCR requires at least one file                        |
      | tcr notes.txt     | TCR only supports .rb, .ex, .exs, .cs, .ts, .js files |
      | tcr dew.rb dew.ex | TCR files must be the same platform                   |

  @tcr
  Scenario: Tcr shows why it is red
    * > dude tcr walter_spec.rb walter.rb
      | 1 example, 1 failure        |
      | git checkout walter_spec.rb |
      | git checkout walter.rb      |
