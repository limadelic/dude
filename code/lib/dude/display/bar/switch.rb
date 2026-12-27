require_relative '../../bin'
require_relative '../../local/session'
require_relative '../../settings/settings_file'
require_relative '../../settings/settings_record'
require_relative 'entry'

module Dude
  module Display
    class Bar
      class Switch
        def self.file
          path = File.join(Local::Session.home, 'settings.json')
          Settings::SettingsFile.new(path)
        end

        def initialize(
          state, command: "#{Bin.path} bar", file: Switch.file,
          record: Settings::SettingsRecord.new
        )
          @state = state
          @command = command
          @file = file
          @record = record
        end

        def on
          settings = allowed
          entry = entry(settings)
          return puts('bar is on already') if entry.aimed?

          save(settings, entry.aim)
          puts 'bar is on'
        end

        def off
          settings = allowed
          return forget('bar is off already') if entry(settings).gone?

          @file.write(settings.except('statusLine'))
          forget('bar is off')
        end

        def word = entry(read).ours? ? 'on' : 'off'

        private

        def read = @file.read || abort('settings.json is not valid JSON')

        def allowed
          settings = read
          abort('another status line is there') if entry(settings).other?
          settings
        end

        def entry(settings) = Entry.new(@command, settings['statusLine'])

        def save(settings, line)
          @file.write(settings.merge('statusLine' => line))
          @record.statusline(line)
        end

        def forget(words)
          @state.forget
          @record.forget_statusline
          puts words
        end
      end
    end
  end
end
