require_relative '../local/session'
require_relative '../settings/settings_file'
require_relative 'bar_state'
require_relative 'bar_show'
require_relative '../bin'
require_relative '../settings/settings_record'

module Dude
  module Display
    class Bar
      SHOWN = StatusLine::SectionBuilder::PIECES.keys.map { BarState.shown(_1) }
      USAGE = <<~TEXT.chomp
        Usage: dude bar [on|off|PIECE|PIECE on|off|sort [PIECE...]]
        pieces: #{SHOWN.join(' ')}
      TEXT
      SWITCHES = %w[on off].freeze
      SORT = 'sort'
      WORDS = [*SHOWN, *SWITCHES, SORT].freeze
      OURS = %w[bar status_line].freeze

      def initialize(
        bin: Bin.path,
        path: File.join(Local::Session.home, 'settings.json'),
        pieces: BarState.new,
        record: Settings::SettingsRecord.new
      )
        @bin = bin
        @file = Settings::SettingsFile.new(path)
        @pieces = pieces
        @record = record
      end

      def run(words)
        dispatch(words.map { BarState.name_of(_1) })
      end

      def on?(settings = read)
        entry = settings['statusLine']
        entry.is_a?(Hash) && entry['command'] == command
      end

      private

      def dispatch(words)
        return BarShow.new.run(words) if show?(words)
        return sort(words.drop(1)) if words.first == SORT
        return piece(*words) if words.size == 2 && SWITCHES.include?(words[1])
        return send(words.first) if switch?(words)

        refuse(words)
      end

      def refuse(words)
        bad = (words - @pieces.names - SWITCHES).first
        abort(bad && words.size < 3 ? "no piece named #{bad}" : USAGE)
      end

      def list
        puts "bar #{ours?(read['statusLine']) ? 'on' : 'off'}"
        @pieces.states.each do |name, on|
          puts "#{BarState.shown(name)} #{on ? 'on' : 'off'}"
        end
      end

      def piece(name, word)
        return abort "no piece named #{name}" unless @pieces.names.include? name
        return abort('bar.json is not valid JSON') unless @pieces.valid?

        @pieces.set(name, word == 'on')
        puts "#{BarState.shown(name)} is #{word}"
      end

      def sort(named)
        bad = (named - @pieces.names).first
        return abort("no piece named #{bad}") if bad
        return abort('bar.json is not valid JSON') unless @pieces.valid?

        @pieces.sort(named)
        list
      end

      def show?(words)
        words.empty? || (words.size == 1 && @pieces.names.include?(words.first))
      end

      def switch?(words) = words.size == 1 && SWITCHES.include?(words.first)

      def on = add(read)

      def off = remove(read)

      def read = @file.read || abort('settings.json is not valid JSON')

      def add(settings)
        entry = settings['statusLine']
        return abort('another status line is there') if entry && !ours?(entry)
        return puts('bar is on already') if on?(settings)

        save(settings, entry_for(entry))
        puts 'bar is on'
      end

      def save(settings, line)
        @file.write(settings.merge('statusLine' => line))
        @record.statusline(line)
      end

      def remove(settings)
        entry = settings['statusLine']
        return forget('bar is off already') unless entry
        return abort('another status line is there') unless ours?(entry)

        @file.write(settings.except('statusLine'))
        forget('bar is off')
      end

      def forget(words)
        @pieces.forget
        @record.forget_statusline
        puts words
      end

      def ours?(entry)
        return false unless entry.is_a?(Hash) && entry['command'].is_a?(String)

        bin, word = entry['command'].split.last(2)
        OURS.include?(word) && File.basename(bin.to_s) == 'dude'
      end

      def entry_for(entry)
        return entry.merge('command' => command) if entry

        { 'type' => 'command', 'command' => command, 'padding' => 0 }
      end

      def command = "#{@bin} bar"
    end
  end
end
