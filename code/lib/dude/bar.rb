require_relative 'local/session'
require_relative 'settings_file'
require_relative 'bar_state'

module Dude
  class Bar
    USAGE = 'Usage: dude bar [on|off|PIECE on|off]'
    SWITCHES = %w[on off].freeze

    def initialize(
      bin: File.expand_path($PROGRAM_NAME),
      path: File.join(Local::Session.home, 'settings.json'),
      pieces: BarState.new
    )
      @bin = bin
      @file = SettingsFile.new(path)
      @pieces = pieces
    end

    def run(words)
      return on if words == ['on']
      return off if words == ['off']
      return list if words.empty?
      return piece(*words) if words.size == 2 && SWITCHES.include?(words[1])

      abort(USAGE)
    end

    private

    def list
      puts "bar #{ours?(read['statusLine']) ? 'on' : 'off'}"
      @pieces.states.each { |name, on| puts "#{name} #{on ? 'on' : 'off'}" }
    end

    def piece(name, word)
      return abort("no piece named #{name}") unless @pieces.names.include?(name)
      return abort('bar.json is not valid JSON') unless @pieces.valid?

      @pieces.set(name, word == 'on')
      puts "#{name} is #{word}"
    end

    def on
      add(read)
    end

    def off
      remove(read)
    end

    def read
      @file.read || abort('settings.json is not valid JSON')
    end

    def add(settings)
      entry = settings['statusLine']
      return abort('another status line is there') if entry && !ours?(entry)
      return puts('bar is on already') if entry && entry['command'] == command

      @file.write(settings.merge('statusLine' => entry_for(entry)))
      puts 'bar is on'
    end

    def remove(settings)
      entry = settings['statusLine']
      return puts('bar is off already') unless entry
      return abort('another status line is there') unless ours?(entry)

      @file.write(settings.except('statusLine'))
      puts 'bar is off'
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
