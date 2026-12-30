require_relative '../../terminal'
require_relative '../../env'
require_relative '../../claude/settings/settings_file'
require_relative '../../claude/settings/settings_record'
require_relative 'entry'

module Dude
  module Interface
    class Bar
      class Switch
        include Claude::Settings

        def self.file
          path = File.join(Env.claude, 'settings.json')
          SettingsFile.new(path)
        end

        def initialize(
          state, command: "#{Env.bin} bar", file: Switch.file,
          record: SettingsRecord.new
        )
          @state = state
          @command = command
          @file = file
          @record = record
        end

        def on
          settings = allowed
          entry = Entry.new(@command, settings['statusLine'])
          return Terminal.puts('bar is on already') if entry.aimed?

          save(settings, entry.aim)
          Terminal.puts 'bar is on'
        end

        def off
          settings = allowed
          entry = Entry.new(@command, settings['statusLine'])
          return forget('bar is off already') if entry.gone?

          @file.write(settings.except('statusLine'))
          forget('bar is off')
        end

        def on? = Entry.new(@command, read['statusLine']).ours?

        def word = on? ? 'on' : 'off'

        private

        def read
          @file.read || Terminal.abort('settings.json is not valid JSON')
        end

        def allowed
          settings = read
          if Entry.new(@command, settings['statusLine']).other?
            Terminal.abort('another status line is there')
          end
          settings
        end

        def save(settings, line)
          @file.write(settings.merge('statusLine' => line))
          @record.put('statusLine', line)
        end

        def forget(words)
          @state.forget
          @record.put('statusLine', nil)
          Terminal.puts words
        end
      end
    end
  end
end
