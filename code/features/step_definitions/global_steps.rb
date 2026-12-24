require_relative '../support/global_check'

World(GlobalCheck)

Given('the global CLAUDE.md is') do |text|
  write_global(text.b)
end

Given('the global CLAUDE.md has a bad byte') do
  write_global("# Bad\n\nBad byte: \xFF here.\n\n# Other\n\n- other\n".b)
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

Given('the global CLAUDE.md cannot be read') do
  File.chmod(0, global_path)
end

Given('the locale is C') do
  @locale_c = true
  write_zshrc
end

Then('the output is the global CLAUDE.md bytes') do
  expected = File.binread(global_path)
  raise "Expected the file bytes in:\n#{@screen}" unless @screen.b == expected
end

Then(/^the output is the global CLAUDE\.md bytes before "([^"]+)"$/) do |mark|
  file = File.binread(global_path)
  expected = file[0...file.index(mark.b)].rstrip + "\n"
  bytes = @screen.b
  raise "Expected bytes before #{mark} in:\n#{@screen}" unless bytes == expected
end
