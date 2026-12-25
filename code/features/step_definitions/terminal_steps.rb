require_relative '../support/dude_grammar'
require_relative '../support/pty_run'
require_relative '../support/screen_text'
require_relative '../support/terminal_check'

World(PtyRun)
World(ScreenText)
World(TerminalCheck)

Given(/^from the home folder$/) do
  @folder = @home
end

Given(/^the claude trusts no folder$/) do
  write_trusted('')
end

Given(/^the claude trusts "([^"]+)"$/) do |name|
  write_trusted(File.realpath(File.join(@home, name)))
end

Given(/^the claude trusts every folder$/) do
  write_trusted('*')
end
