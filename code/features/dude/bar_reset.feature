@roster:barmodels
Feature: Bar off forgets the pieces that were off

  Scenario: Bar on after bar off shows the models again
    * > dude bar on
      """
      bar is on
      """
    * > dude bar models off
      """
      models is off
      """
    * > dude bar off
      """
      bar is off
      """
    * > dude bar on
      """
      bar is on
      """
    * > dude bar
      """
      🧠 █████░░░░ 🌞 ░░░░░░░░░ 🌛 ░░░░░░░░░ 🎭⁶🐸⁴
      """
