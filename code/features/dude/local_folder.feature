Feature: Local of a session found from its folder in the roster

  @roster:folders
  Scenario: A solo session in a subfolder gets the solo local
    * hook {"session_id":"sid-zed","cwd":"$HOME/zed/src"} prints local $HOME/zed/CLAUDE.local.md

  @roster:folders
  Scenario: An idol session in a subfolder gets the local of its dom
    * hook {"session_id":"sid-reef-sage","cwd":"$HOME/reef/.claude/silos/sage/notes"} prints local $HOME/reef/.claude/silos/sage/CLAUDE.local.md

  @roster:folders
  Scenario: A fork of a solo in a subfolder gets the fork local
    * hook {"session_id":"sid-spark","cwd":"$HOME/zed/src"} prints local $HOME/zed/CLAUDE.local.spark.md

  @roster:folders
  Scenario: Two idols of one role in two doms get two locals
    * hook {"session_id":"sid-reef-sage","cwd":"$HOME/reef/.claude/silos/sage/notes"} prints local $HOME/reef/.claude/silos/sage/CLAUDE.local.md
    * hook {"session_id":"sid-dune-sage","cwd":"$HOME/dune/.claude/silos/sage/notes"} prints local $HOME/dune/.claude/silos/sage/CLAUDE.local.md

  @roster:folders
  Scenario: A don gets the local in its dom folder
    * hook {"session_id":"sid-bay-reed","cwd":"$HOME/bay/src"} prints local $HOME/bay/CLAUDE.local.md

  @roster:folders
  Scenario: A fork of a don gets the fork local in the dom folder
    * hook {"session_id":"sid-bay-reed-tide","cwd":"$HOME/bay/src"} prints local $HOME/bay/CLAUDE.local.tide.md

  @roster:folders
  Scenario: An idol in a folder with its full name gets that local
    * hook {"session_id":"sid-moss-fern","cwd":"$HOME/moss/.claude/silos/moss.fern/notes"} prints local $HOME/moss/.claude/silos/moss.fern/CLAUDE.local.md

  @roster:folders
  Scenario: The home of a don wins over its dom folder
    * hook {"session_id":"sid-elm-wren","cwd":"$HOME/elm"} prints local $HOME/wren/CLAUDE.local.md

  @roster:folders
  Scenario: The short folder of an idol wins over the full one
    * hook {"session_id":"sid-fir-lark","cwd":"$HOME/fir/.claude/silos/fir.lark"} prints local $HOME/fir/.claude/silos/lark/CLAUDE.local.md

  @roster:folders
  Scenario: An idol with no dom in its name gets the local in its home
    * hook {"session_id":"sid-lark","cwd":"$HOME/fir"} prints local $HOME/personas/lark/CLAUDE.local.md
