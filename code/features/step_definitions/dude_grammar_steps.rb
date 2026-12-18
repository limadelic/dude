require_relative '../support/dude_grammar'

World(DudeGrammar)

When(/^> dude (.+)$/) do |args, *rest|
  dude_run(args)
  screen_check(rest.first) if rest.first
end
