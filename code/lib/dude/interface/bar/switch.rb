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

        OTHER = 'another status line is there'.freeze
        ON_OTHER = 'another status line is in ~/.claude/settings.json, ' \
          'take it out and type: dude bar on'.freeze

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

        def on = @file.hold { turn_on }

        def off = @file.hold { turn_off }

        def on? = Entry.new(@command, read['statusLine']).ours?

        def word = on? ? 'on' : 'off'

        private

        def turn_on
          settings = allowed(ON_OTHER)
          entry = Entry.new(@command, settings['statusLine'])
          return Terminal.puts('bar is on already') if entry.aimed?

          save(settings, entry.aim)
          Terminal.puts 'bar is on'
        end

        def turn_off
          settings = allowed(OTHER)
          entry = Entry.new(@command, settings['statusLine'])
          return forget('bar is off already') if entry.gone?

          @file.write(settings.except('statusLine'))
          forget('bar is off')
        end

        def read
          @file.read || Terminal.abort(SettingsFile.broken)
        end

        def allowed(refusal)
          settings = read
          if Entry.new(@command, settings['statusLine']).other?
            Terminal.abort(refusal)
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
