require_relative '../local/session'
require_relative '../files'
require_relative '../minion/limits'
require_relative 'settings_file'

module Dude
  module Settings
    def self.record(...) = SettingsRecord.new(...)
    def self.record_class = SettingsRecord

    class SettingsRecord
      def initialize(
        path = File.join(Local::Session.home, 'dude', 'settings.json')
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

      def timeout = current['timeout']

      def set_timeout(value) = put('timeout', value)

      def rename_dudes(names)
        names.each do |old, new|
          put('timeout', Minion::Limits.new(timeout).renamed(old, new))
          put('pictures', rename_pics(old, new))
        end
      end

      private

      def rename_pics(old, new)
        list = Array(current['pictures'])
        return list unless list.include?(old)

        list.map { _1 == old ? new : _1 }.uniq
      end

      def put(part, value)
        record = current
        gone = value.nil? || value.empty?
        after = gone ? record.except(part) : record.merge(part => value)
        return if after == record

        after.empty? ? delete : @file.write(after)
      end

      def current = @file.read || {}

      def recorded(part) = current[part] || []

      def delete
        Files.delete(@path) if Files.exist?(@path)
      end
    end
  end
end
