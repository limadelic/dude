@roster:finches
Feature: Help shows the commands and the words of a sentence

  Scenario: Help lists the commands, the filters and the sentence commands
    * > dude help
      | dude help |
      | dude yolo |
      | dude bar |
      | Sentence: dude FILTERS [COMMAND] |
      | Sentence filters: |
      | ls |
      | Sentence commands: |
      | on off |
      | mv new |
      | exit 0 |
    * the output has no word "silo"
    * the output has no word "silos"
