require 'json'
require 'shellwords'
require 'fileutils'

module TerminalCheck
  def write_trusted(text)
    path = File.join(@home, '.claude', 'trusted')
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  def hook_commands(name)
    groups = JSON.parse(claude_settings(name)).dig('hooks', 'SessionStart')
    groups.flat_map { |group| group['hooks'] }.map { |hook| hook['command'] }
  end

  def claude_settings(name)
    lines = File.read(File.join(@bin, 'claude.log')).lines
    line = lines.reverse.find { |text| text.include?("--bg --name #{name} ") }
    line[/--settings (.+?) --dangerously/, 1]
  end

  def hook_output(command)
    capture(*Shellwords.split(command))
    @screen
  end
end
