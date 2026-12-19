require 'open3'
require_relative '../support/compact_write'
require_relative '../support/dude_grammar'

World(DudeGrammar)
World(CompactWrite)

When(/^the model replies$/) do |table|
  write_model_reply(table.raw)
end

Given(/^the local "([^"]+)" is saved$/) do |path|
  remember_local(path)
end

Then(/^the local "([^"]+)" is unchanged$/) do |path|
  local_unchanged(path)
end

When(/^> dude (.+)$/) do |args, *rest|
  dude_run(args)
  screen_check(rest.first) if rest.first
end

When(/^hook (\{.+\}) prints local (\S+)$/) do |json, path|
  raise 'no @roster tag: refusing to run on the real home' unless @home

  @output, status = Open3.capture2e(
    { 'HOME' => @home }, 'zsh', '-lic', 'dude local',
    stdin_data: json.gsub('$HOME', @home)
  )
  @status = status.exitstatus
  exit_check(0)
  expected = path.gsub('$HOME', File.realpath(@home))
  found = plain.lines.map(&:strip).any? do |line|
    line.match?(/\AYour local: #{Regexp.escape(expected)}(?:[. ]|\z)/)
  end
  raise "Expected local #{expected} in:\n#{plain}" unless found
end

Before('@roster:folders or @roster:stops or @roster:checked') do
  files = Dir.glob(File.join(@home, '**', '*.{json,md}'), File::FNM_DOTMATCH)
  files.each do |path|
    File.write(path, File.read(path).gsub('$HOME', File.realpath(@home)))
  end
end
