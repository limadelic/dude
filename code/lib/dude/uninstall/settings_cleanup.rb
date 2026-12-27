require 'fileutils'
require_relative '../settings/settings_file'
require_relative '../settings/settings_record'
require_relative '../settings/recorded_hooks'
require_relative 'backup'

module Dude
  class Uninstall
    class SettingsCleanup
      INVALID = 'settings.json, which is not valid JSON'.freeze
      READ_ONLY = 'settings.json is read-only, so its dude lines stay'.freeze
      STATUS = 'a dude status line in settings.json, ' \
        'edited or not recorded'.freeze
      HOOKS = 'dude hook lines in settings.json, ' \
        'edited or not recorded'.freeze

      def initialize(path, record_path, folder,
        file: Settings::SettingsFile.new(path), backup: Backup.new,
        record: Settings::SettingsFile.new(record_path))
        @path = path
        @folder = folder
        @file = file
        @backup = backup
        @record = record.read || {}
      end

      def run
        data = @file.read
        return [INVALID] unless data

        left = clean(data)
        return notes(left) if left == data

        change(left)
      end

      def record_left?
        data = @file.read
        return true unless data

        hooks = recorded_hooks & Settings::SettingsRecord.hook_lines(data)
        status_left?(data) || hooks.any?
      end

      private

      def change(left)
        return [READ_ONLY] unless @file.writable?

        write(left)
        notes(left)
      end

      def write(left)
        @backup.copy(@path, File.join(@folder, 'settings.json'))
        @file.write(left)
      end

      def clean(data)
        data = data.except('statusLine') if recorded_status?(data)
        Settings::RecordedHooks.new(recorded_hooks).strip(data)
      end

      def recorded_hooks = @record.fetch('hooks', [])

      def recorded_status?(data)
        recorded = @record['statusLine']
        !recorded.nil? && data['statusLine'] == recorded
      end

      def status_left?(data)
        recorded = @record['statusLine']
        status = data['statusLine']
        recorded.is_a?(Hash) && status.is_a?(Hash) &&
          status['command'] == recorded['command']
      end

      def notes(data)
        [status_note(data), hooks_note(data)].compact
      end

      def status_note(data)
        status = data['statusLine']
        STATUS if status.is_a?(Hash) && dude?(status['command'])
      end

      def hooks_note(data)
        lines = Settings::SettingsRecord.hook_lines(data)
        HOOKS if lines.any? { dude?(_1['command']) }
      end

      def dude?(command)
        File.basename(command.to_s.split.first.to_s) == 'dude'
      end
    end
  end
end
