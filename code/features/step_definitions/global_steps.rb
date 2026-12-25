require_relative '../support/global_check'

World(GlobalCheck)

Given('the global CLAUDE.md is') do |text|
  write_global(text.b)
end

Given('the global CLAUDE.md is missing') do
  move_global_away
end
