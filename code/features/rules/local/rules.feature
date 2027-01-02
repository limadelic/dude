@roster:sections
Feature: Rules
  Rules prints the rules of the caller, then the global rules that no local key has.

  Rule: The caller's rules come first, then the global

    @dude:sprig @roster:whoami
    Scenario: The caller's rules come first, then the global rules that no local key has
      * > dude rules
        """
        lark ⑂ sprig
        1  keep the sprouts damp
        global
        - names: one word
        """

    @roster:plainrules
    Scenario: A caller with no name gets the global rules with their rows
      * > dude rules
        """
        global
        - keep the sprouts damp: twice a day
          or more when it is hot
        - names: one word
        """

  Rule: A named dude gets only its local section

    @dude:sprig @roster:whoami
    Scenario: A named dude gets its local section only
      * > dude sprig rules
        """
        lark ⑂ sprig
        1  keep the sprouts damp
        """
