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
