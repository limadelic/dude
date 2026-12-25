require 'fileutils'
require 'json'
require 'open3'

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
