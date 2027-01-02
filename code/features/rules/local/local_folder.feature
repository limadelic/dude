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
  Scenario: A don gets the local in its dom folder
    * > dude local < ~/don_in_dom_folder.json
      """
      Your local: ~/bay/CLAUDE.local.md.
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
