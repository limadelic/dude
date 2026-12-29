@roster:none
Feature: With no dude at all, a command says to start or make one

  Scenario: Each command with no dude at all starts with yolo first
    * > dude bar
      | no dudes yet, start with: dude yolo |
    * > dude color blue
      | no dudes yet, start with: dude yolo |
    * > dude off
      | no dudes yet, start with: dude yolo |
    * > dude mv walter
      | no dudes yet, start with: dude yolo |
    * > dude rm
      | no dudes yet, start with: dude yolo |
    * > dude on
      | no dudes yet, start with: dude yolo |

  @settings:yes
  Scenario: On with no dude and the yes makes one first
    * > dude on
      | no dudes yet, make one with: dude new |
