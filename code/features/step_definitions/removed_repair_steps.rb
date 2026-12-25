require 'fileutils'
require 'json'

Given(
  /^the home file "([^"]+)" says "([^"]*)"$/
) do |path, text|
  raise 'no home: refusing to write outside the made-up home' unless @home

  full = File.join(@home, path)
  FileUtils.mkdir_p(File.dirname(full))
  File.write(full, text)
end

Then(
  /^the home file "([^"]+)" reads "([^"]*)"$/
) do |path, text|
  actual = File.read(File.join(@home, path))
  raise "#{path} reads #{actual.inspect}" unless actual == text
end

Then(
  /^the home file "([^"]+)" is the same bytes as the fixture "([^"]+)"$/
) do |path, fixture|
  actual = File.binread(File.join(@home, path))
  expected = File.binread(File.join(DudeGrammar::FIXTURES, fixture))
  raise "#{path} differs from #{fixture}" unless actual == expected
end

def roster_row(name)
  path = File.join(@home, ".claude/dude/roster.json")
  row = JSON.load_file(path)["silos"][name]
  raise "#{name} has no row" unless row

  row
end

Then(
  /^the roster row of "([^"]+)" has no "([^"]+)"$/
) do |name, key|
  raise "#{name} still has #{key}" if roster_row(name).key?(key)
end

Then(
  /^the roster row of "([^"]+)" has "([^"]+)" set to "([^"]+)"$/
) do |name, key, value|
  actual = roster_row(name)[key]
  raise "#{name} has #{key} #{actual.inspect}" unless actual == value
end

Then(
  /^the off row of "([^"]+)" has id "([^"]+)"$/
) do |name, id|
  path = File.join(@home, '.claude', 'dude', 'off.json')
  row = JSON.parse(File.read(path)).fetch(name)
  raise "#{name} off row has #{row['id']}" unless row['id'] == id
end

Given(
  /^the parked silo "([^"]+)" is in off\.json at "([^"]+)" with id "([^"]+)"$/
) do |name, folder, id|
  path = File.join(@home, '.claude', 'dude', 'off.json')
  FileUtils.mkdir_p(File.dirname(path))
  File.write(
    path,
    JSON.generate(name => { 'id' => id, 'cwd' => File.join(@home, folder) })
  )
  touch_transcript(id)
end
