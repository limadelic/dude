require_relative 'terminal'
require_relative 'local/session'
require_relative 'settings/settings_file'
require_relative 'env'
require_relative 'settings/settings_record'
require_relative 'hooks/groups'
require_relative 'hooks/wiring'

module Dude
  class Hooks
    def self.words = WORDS

    USAGE = 'Usage: dude hooks [on|off]'.freeze
    WORDS = %w[on off].freeze
    include Wiring

    def initialize(
      bin: Env.bin,
      path: File.join(Local::Session.home, 'settings.json'),
      record: Settings::SettingsRecord.new,
      groups: Groups.new(bin),
      file: Settings::SettingsFile.new(path)
    )
      @groups = groups
      @file = file
      @record = record
    end

    def run(words)
      Terminal.abort(USAGE) unless words.size == 1 && WORDS.include?(words[0])
      send(words[0])
    end

    def on?(data = read) = @groups.place(data) == data

    private

    def read = @file.read || Terminal.abort('settings.json is not valid JSON')

    def on
      data = read
      return Terminal.puts('hooks are on already') if on?(data)

      save(data, @groups.place(data))
      Terminal.puts 'hooks are on'
    end

    def save(before, after)
      @file.write(after)
      @record.add_hooks(before, after)
    end

    def off
      data = read
      left = @groups.clear(data)
      return forget('hooks are off already') if left == data

      @file.write(left)
      forget('hooks are off')
    end

    def forget(words)
      @record.forget_hooks
      Terminal.puts words
    end
  end
end
