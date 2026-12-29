Feature: dude bar PIECE PIECE prints only these pieces, in the order typed

  @roster:barred
  Scenario: dude bar usage brain prints the usage first and the brain last
    * > dude bar usage brain
      """
      🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░ 🧠 █████░░░░
      """

  @roster:barred
  Scenario: dude bar brain foo names the word that is no piece
    * > dude bar brain foo
      """
      no piece named foo, pick from: brain, sun, moon, usage, models
      """

  @roster:barred
  Scenario: dude bar brain star names the word that is no piece with the pick list
    * > dude bar brain star
      """
      no piece named star, pick from: brain, sun, moon, usage, models
      """

  @roster:barred
  Scenario: dude bar brain usage foo names the word that is no piece after pieces
    * > dude bar brain usage foo
      """
      no piece named foo, pick from: brain, sun, moon, usage, models
      """

  @roster:barnamed
  Scenario: dude lark bar brain models prints the brain and the models of lark
    * > dude lark bar brain models
      """
      🧠 █████▓▓▓░ 🎭⁶🐸⁴
      """

  @roster:barnamed
  Scenario: dude lark bar models brain prints the models first and the brain last
    * > dude lark bar models brain
      """
      🎭⁶🐸⁴ 🧠 █████▓▓▓░
      """

  @roster:barnamed
  Scenario: dude lark bar context models prints the brain and the models of lark
    * > dude lark bar context models
      """
      🧠 █████▓▓▓░ 🎭⁶🐸⁴
      """

  @roster:barnamed
  Scenario: dude lark bar brain foo names the word that is no piece after a piece
    * > dude lark bar brain foo
      """
      no piece named foo, pick from: brain, sun, moon, usage, models
      """

  @roster:barnamed
  Scenario Outline: dude lark <words> is refused for a switch or sort
    * > dude lark <words>
      """
      <out> takes no name
      """

    Examples:
      | words         | out           |
      | bar off       | bar off       |
      | bar on        | bar on        |
      | bar sort      | bar sort      |
      | bar brain off | bar brain off |

  @roster:barnamed
  Scenario: A refused name bar off leaves the bar as it was
    * > dude lark bar off
      """
      bar off takes no name
      """
    * > dude lark bar
      """
      🧠 █████▓▓▓░ 🌞 ████░░░░░ 🌛 ██░░░░░░░ 🎭⁶🐸⁴
      """
