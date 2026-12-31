require 'json'
require_relative '../../files'
require_relative 'git_check'
require_relative 'mover'

module Dude
  module Start
    class Uninstall
      class StateFiles
        REASON = GitCheck::REASON

        PATHS = %w[
          dude/bar.json dude/settings.json dude/usage_cache.json
          dude/usage_cache.json.lock dude/rug.json .spend-cache.json
          status.json
        ].freeze
        KEYS = {
          'status.json' => %w[
            base spent date month_spend_at_day_start days_left
          ],
          '.spend-cache.json' => %w[updated_at spend limit]
        }.freeze

        def initialize(
          home, folder, keep: [], git: GitCheck.new, mover: Mover
        )
          @home, @folder, @keep = home, folder, keep
          @git, @mover = git, mover
        end

        def run
          present = PATHS.select { file?(_1) && !@keep.include?(_1) }
          present.filter_map { review(_1) }
        end

        private

        def file?(path) = Files.file?(File.join(@home, path))

        def review(path)
          from = File.join(@home, path)
          reason = keep_reason(path, from)
          return "#{path} (#{reason})" if reason
          return if @mover.move(from, File.join(@folder, path))

          "#{path} (cannot move)"
        end

        def keep_reason(path, from)
          return REASON if @git.tracked?(from)

          'not written by dude' if KEYS[path] && !dude_json?(from, KEYS[path])
        end

        def dude_json?(from, keys)
          data = JSON.parse(Files.read(from))
          data.is_a?(Hash) && !data.empty? && (data.keys - keys).empty?
        rescue StandardError
          false
        end
      end
    end
  end
end
