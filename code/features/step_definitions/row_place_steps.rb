require_relative '../support/row_place'

World(RowPlace)

Given('the row of {string} is under the folder {string}') do |name, folder|
  put_row(name, folder)
end

Given('the live session of {string} runs in {string}') do |name, folder|
  put_live(name, File.join(File.realpath(@home), folder))
end

Then('the row of {string} is under the label {string}') do |name, folder|
  label_check(name, folder)
  live_check(name, folder)
end

Then('the live session of {string} is under {string}') do |name, folder|
  live_check(name, folder)
end
