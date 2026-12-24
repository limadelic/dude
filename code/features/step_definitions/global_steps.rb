require_relative '../support/global_check'

World(GlobalCheck)

Given('the global CLAUDE.md is') do |text|
  write_global(text.b)
end

Given('the global CLAUDE.md has a bad byte') do
  write_global("# Bad\n\nBad byte: \xFF here.\n".b)
end

Given('the global CLAUDE.md is missing') do
  move_global_away
end

Given('the global CLAUDE.md is saved') do
  remember_global
end

Then('the global CLAUDE.md is unchanged') do
  global_unchanged
end
