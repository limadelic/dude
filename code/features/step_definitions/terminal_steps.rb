require_relative '../support/dude_grammar'
require_relative '../support/pty_run'
require_relative '../support/screen_text'
require_relative '../support/terminal_check'

World(PtyRun)
World(ScreenText)
World(TerminalCheck)
