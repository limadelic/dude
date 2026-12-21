require_relative '../support/dude_grammar'
require_relative '../support/screen_text'

World(DudeGrammar)
World(ScreenText)

When(/^> dude (.+)$/) do |args, *rest|
  dude_run(args)
  screen_check(rest.first) if rest.first
end

Then(/^the screen shows$/) do |text|
  screen_text(text)
end
