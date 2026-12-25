require_relative '../support/bar_check'

World(BarCheck)

Given('the settings.json is') do |text|
  write_settings(text)
end

Given('the settings.json is remembered') do
  remember_settings
end

Then('the settings.json holds') do |text|
  settings_check(text)
end

Then('the settings.json is unchanged') do
  settings_unchanged
end

Given('the bar file is') do |text|
  write_bar_file(text)
end

Given('the bar file is remembered') do
  remember_bar_file
end

Then('the bar file holds') do |text|
  bar_file_check(text)
end

Then('the bar file is unchanged') do
  bar_file_unchanged
end

Given('the record is') do |text|
  write_record(text)
end

Given('the record is remembered') do
  remember_record
end

Then('the record holds') do |text|
  record_check(text)
end

Then('the record is unchanged') do
  record_unchanged
end

When('the status line runs') do
  status_line_run
end

Then('the bar line has {string}') do |text|
  raise "Expected '#{text}' in:\n#{@screen}" unless @screen.include?(text)
end

Then('the bar line has no {string}') do |text|
  raise "Found '#{text}' in:\n#{@screen}" if @screen.include?(text)
end

Then('the bar line is empty') do
  raise "Expected an empty line, got:\n#{@screen}" unless @screen.strip.empty?
end
