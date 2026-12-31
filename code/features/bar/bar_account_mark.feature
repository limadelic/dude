@roster:barlogin
Feature: dude bar account ICON sets the mark of the logged in account

  Scenario: dude bar account ICON shows the mark in the bar
    * > dude bar account 🎪
      """
      🎪
      """
    * > dude bar account
      """
      🎪
      """
    * > dude bar account 🐙
      """
      🐙
      """
    * > dude bar account
      """
      🐙
      """
