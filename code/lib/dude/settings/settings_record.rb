require_relative '../env'
require_relative '../files'
require_relative 'settings_file'

module Dude
  module Settings
    class SettingsRecord
      def initialize(
        path = File.join(Env.claude, 'dude', 'settings.json')
      )
        @path = path
        @file = SettingsFile.new(path)
      end

      def self.hook_lines(settings)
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

      def statusline(entry) = put('statusLine', entry)

      def forget_bar = put('statusLine', nil)

      def add_hooks(before, after)
        now = SettingsRecord.hook_lines(after)
        kept = recorded('hooks').select { now.include?(_1) }
        put('hooks', kept | (now - SettingsRecord.hook_lines(before)))
      end

      def forget_hooks = put('hooks', nil)

      def part(name) = current[name]

      def put(name, value)
        record = current
        gone = value.nil? || value.empty?
        after = gone ? record.except(name) : record.merge(name => value)
        return if after == record

        after.empty? ? delete : @file.write(after)
      end

      private

      def current = @file.read || {}

      def recorded(part) = current[part] || []

      def delete
        Files.delete(@path) if Files.exist?(@path)
      end
    end
  end
end
