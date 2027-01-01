require_relative '../terminal'
require_relative '../claude/settings/settings_file'
require_relative '../env'
require_relative '../claude/settings/settings_record'
require_relative 'hooks/groups'
require_relative 'hooks/wiring'
require_relative 'hooks/lines'

module Dude
  module Interface
    class Hooks
      include Claude::Settings

      USAGE = 'Usage: dude hooks [on|off]'.freeze
      WORDS = %w[on off].freeze
      include Wiring

      def initialize(
        path: File.join(Env.claude, 'settings.json'),
        lines: Lines.new,
        groups: Groups.new(Env.bin),
        file: SettingsFile.new(path)
      )
        @groups = groups
        @file = file
        @lines = lines
      end

      def run(words)
        Terminal.abort(USAGE) unless words.size == 1 && WORDS.include?(words[0])
        @file.hold { send(words[0]) }
      end

      def on?(data = read) = @groups.place(data) == data

      private

      def read = @file.read || Terminal.abort(SettingsFile.broken)

      def on
        data = read
        return Terminal.puts('hooks are on already') if on?(data)

        save(data, @groups.place(data))
        Terminal.puts 'hooks are on'
      end

      def save(before, after)
        @file.write(after)
        @lines.add(before, after)
      end

      def off
        data = read
        left = @groups.clear(data)
        return forget('hooks are off already') if left == data

        @file.write(left)
        forget('hooks are off')
      end

      def forget(words)
        @lines.forget
        Terminal.puts words
      end
    end
  end
end
