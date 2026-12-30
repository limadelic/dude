require_relative '../../claude/settings/settings_record'

module Dude
  module Interface
    class Hooks
      class Lines
        SettingsRecord = Claude::Settings::SettingsRecord

        def self.of(settings)
          (settings['hooks'] || {}).flat_map do |event, groups|
            (groups || []).flat_map do |group|
              Array(group['hooks']).map { |entry| line_of(event, group, entry) }
            end
          end
        end

        def self.line_of(event, group, entry)
          {
            'event' => event,
            'matcher' => group['matcher'],
            'command' => entry['command']
          }.compact
        end

        def initialize(record = SettingsRecord.new)
          @record = record
        end

        def add(before, after)
          now = Lines.of(after)
          kept = (@record.part('hooks') || []).select { now.include?(_1) }
          @record.put('hooks', kept | (now - Lines.of(before)))
        end

        def forget = @record.put('hooks', nil)
      end
    end
  end
end
