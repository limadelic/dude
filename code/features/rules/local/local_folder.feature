Feature: Local of a session found from its folder in the roster

  @roster:folders
  Scenario: A solo session in a subfolder gets the solo local
    * > dude local < ~/solo_in_subfolder.json
      """
      Your local: ~/zed/CLAUDE.local.md.
      """

  @roster:folders
  Scenario: An idol session in a subfolder gets the local of its dom
    * > dude local < ~/idol_in_subfolder.json
      """
      Your local: ~/reef/.claude/silos/sage/CLAUDE.local.md.
      """

  @roster:folders
  Scenario: A fork of a solo in a subfolder gets the fork local
    * > dude local < ~/fork_in_subfolder.json
      """
      Your local: ~/zed/CLAUDE.local.spark.md (fork of zed). Your parent's local is not yours.
      """

  @roster:folders
  Scenario: A don gets the local in its dom folder
    * > dude local < ~/don_in_dom_folder.json
      """
      Your local: ~/bay/CLAUDE.local.md.
      """

  @roster:folders
  Scenario: A fork of a don gets the fork local in the dom folder
    * > dude local < ~/fork_of_don.json
      """
      Your local: ~/bay/CLAUDE.local.tide.md (fork of bay.reed). Your parent's local is not yours.
      """

  @roster:folders
  Scenario: An idol in a folder with its full name gets that local
    * > dude local < ~/idol_full_name.json
      """
      Your local: ~/moss/.claude/silos/moss.fern/CLAUDE.local.md.
      """

  @roster:folders
  Scenario: The home of a don wins over its dom folder
    * > dude local < ~/don_home_wins.json
      """
      Your local: ~/wren/CLAUDE.local.md.
      """

  @roster:folders
  Scenario: The short folder of an idol wins over the full one
    * > dude local < ~/idol_short_folder_wins.json
      """
      Your local: ~/fir/.claude/silos/lark/CLAUDE.local.md.
      """

  @roster:folders
  Scenario: An idol with no dom in its name gets the local in its home
    * > dude local < ~/idol_no_dom_name.json
      """
      Your local: ~/personas/lark/CLAUDE.local.md.
      """

  @roster:folders
  Scenario: Mv of a fork of a removed core moves its local to the new name
    * > dude bay.reed rm
      | removed: bay.reed |
    * > dude bay.reed ⑂ tide mv crow dom bay
      | bay.reed ⑂ tide is crow now |
    * > cat ~/bay/.claude/dudes/crow/CLAUDE.local.md
      """
      # Bay tide
      """
