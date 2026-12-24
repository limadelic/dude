require_relative 'local/session'
require_relative 'settings_file'

module Dude
  class Bar
    USAGE = 'Usage: dude bar on'

    def initialize(
      bin: File.expand_path($PROGRAM_NAME),
      path: File.join(Local::Session.home, 'settings.json')
    )
      @bin = bin
      @file = SettingsFile.new(path)
    end

    def run(words)
      return abort(USAGE) unless words == ['on']

      on
    end

    private

    def on
      settings = @file.read
      return abort('settings.json is not valid JSON') unless settings

      add(settings)
    end

    def add(settings)
      entry = settings['statusLine']
      return abort('another status line is there') if entry && !ours?(entry)
      return puts('bar is on already') if entry && entry['command'] == command

      @file.write(settings.merge('statusLine' => entry_for(entry)))
      puts 'bar is on'
    end

    def ours?(entry)
      return false unless entry.is_a?(Hash) && entry['command'].is_a?(String)

      bin, word = entry['command'].split.last(2)
      word == 'status_line' && File.basename(bin.to_s) == 'dude'
    end

    def entry_for(entry)
      return entry.merge('command' => command) if entry

      {
        'type' => 'command', 'command' => command, 'padding' => 0
      }
    end

    def command = "#{@bin} status_line"
  end
end
