require 'fileutils'
require 'json'
require_relative 'git_check'
require_relative 'mover'

module Dude
  class Uninstall
    class StateFiles
      PATHS = %w[
        dude/bar.json dude/settings.json dude/usage_cache.json
        dude/usage_cache.json.lock dude/guide.json .spend-cache.json status.json
      ].freeze
      KEYS = {
        'status.json' => %w[
          base spent date month_spend_at_day_start days_left
        ],
        '.spend-cache.json' => %w[updated_at spend limit]
      }.freeze

      def initialize(home, folder, keep: [])
        @home = home
        @folder = folder
        @keep = keep
        @git = GitCheck.new
      end

      def run
        present = PATHS.select { file?(_1) && !@keep.include?(_1) }
        notes = present.filter_map { review(_1) }
        remove_dude_folder
        notes
      end

      private

      def file?(path) = File.file?(File.join(@home, path))

      def review(path)
        from = File.join(@home, path)
        reason = keep_reason(path, from)
        return "#{path} (#{reason})" if reason
        return if Mover.move(from, File.join(@folder, path))

        "#{path} (cannot move)"
      end

      def keep_reason(path, from)
        return GitCheck::REASON if @git.tracked?(from)

        'not written by dude' if KEYS[path] && !dude_json?(from, KEYS[path])
      end

      def dude_json?(from, keys)
        data = JSON.parse(File.read(from))
        data.is_a?(Hash) && !data.empty? && (data.keys - keys).empty?
      rescue StandardError
        false
      end

      def remove_dude_folder
        dir = File.join(@home, 'dude')
        return if File.symlink?(dir) || !Dir.exist?(dir)

        Dir.rmdir(dir) if Dir.empty?(dir)
      end
    end
  end
end
