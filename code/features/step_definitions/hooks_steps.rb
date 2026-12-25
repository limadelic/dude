require 'fileutils'
require 'json'
require 'open3'

Given(/^the session "([^"]+)" is named "([^"]+)"$/) do |id, name|
  dir = File.join(@home, '.claude', 'sessions')
  FileUtils.mkdir_p(dir)
  row = JSON.generate('sessionId' => id, 'name' => name)
  File.write(File.join(dir, "#{id}.json"), row)
end

When(/^the hook "([^"]+)" runs with '(.+)'$/) do |words, input|
  @screen, errors, status = Open3.capture3(
    { 'HOME' => @home }, hook_command(words),
    stdin_data: input.gsub('$HOME', @home), chdir: @home
  )
  @output = @screen + errors
  @status = status.exitstatus
end

Then(/^the output includes '(.+)'$/) do |text|
  raise "Expected #{text} in:\n#{@screen}" unless @screen.include?(text)
end

def hook_command(words)
  path = File.join(@home, '.claude', 'settings.json')
  commands = JSON.parse(File.read(path)).fetch('hooks', {}).values
  commands = commands.flatten.flat_map { |group| group['hooks'] }
  found = commands.map { _1["command"] }.find { ends_with?(_1, words) }
  found || raise("No hook #{words} in #{path}")
end

def ends_with?(command, words)
  command.split.last(words.split.size) == words.split
end
