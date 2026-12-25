require_relative '../support/video1_repo'

World(Video1Repo)

Given('a small word folder in place of the one of macOS') do
  video1_write_words
end

When('the shell runs the line {string}') do |line|
  video1_shell(line.sub('/usr/share/dict', video1_words))
  raise "exit #{@status} for #{line}:\n#{@err}" unless @status.zero?
end
