require_relative '../support/local_file_check'

World(LocalFileCheck)

Given('the local {string} is missing') do |path|
  move_local_away(path)
end

Given('the local {string} is saved') do |path|
  remember_local(path)
end

Then('the local {string} is unchanged') do |path|
  local_unchanged(path)
end
