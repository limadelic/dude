require_relative '../support/row_place'

World(RowPlace)

Given('the row of {string} is under the folder {string}') do |name, folder|
  put_row(name, folder)
end

Given('the row of {string} has no transcript') do |name|
  File.delete(row_state(name)['linkScanPath'])
end

Then('the row of {string} is under the label {string}') do |name, folder|
  label_check(name, folder)
  live_check(name, folder)
end

Then('the job of {string} is under the label {string}') do |name, folder|
  label_check(name, folder)
end
