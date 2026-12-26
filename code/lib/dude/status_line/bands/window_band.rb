require_relative '../../transcript/tally/cache_store'
require_relative '../../transcript/dude_registry'
require_relative '../../transcript/current_dude'
require_relative '../../transcript/dude_usage'
require_relative '../../transcript/band'
require_relative '../../transcript/cache_staleness_checker'
require_relative '../price_table'

module Dude
  module StatusLine
    module Bands
      class WindowBand
        DEFAULT_CACHE_PATH = '~/.claude/dude/usage_cache.json'

        def initialize(session_data, window:, cache: nil, registry: nil,
          cache_path: nil)
          @session = session_data
          @window = window
          @cache = cache
          @registry = registry
          @cache_path = cache_path || File.expand_path(DEFAULT_CACHE_PATH)
        end

        def call
          return nil if cache_is_stale?
          return nil unless current_dude

          band_for_dude(current_dude)
        rescue StandardError
          nil
        end

        def dude_list_data
          return nil if cache_is_stale?

          [dude_usage, dude_registry]
        rescue StandardError
          nil
        end

        private

        def cache_is_stale?
          Dude::Transcript::CacheStalenessChecker.new(@cache_path).stale?
        end

        def band_for_dude(dude_id)
          usage = dude_usage
          return nil if usage.active_count <= 1

          ratio = usage.ratio(dude_id)
          band_color(ratio, usage.active_count) if ratio
        end

        def current_dude
          @current_dude ||=
            Dude::Transcript::CurrentDude.new(dude_registry).call(
              session_name: @session['session_name'],
              customTitle: @session['customTitle'],
              agentName: @session['agentName']
            )
        end

        protected

        def dude_registry
          @registry ||= Dude::Transcript::DudeRegistry.new.tap(&:load)
        end

        def dude_usage
          @dude_usage ||= Dude::Transcript::DudeUsage.new(
            cache_store, sessions_to_dudes, @window
          )
        end

        private

        def cache_store
          @cache ||= Dude::Transcript::Tally::CacheStore.new.load(price_table)
        end

        def price_table
          @price_table ||= Dude::StatusLine::PriceTable.new
        end

        def sessions_to_dudes
          roster = dude_registry.roster

          session_ids.each_with_object({}) do |session_id, map|
            dude_id = find_dude_for_session(session_id, roster)
            map[session_id] = dude_id if dude_id
          end
        end

        def find_dude_for_session(session_id, roster)
          roster.each_value do |dude_data|
            return dude_data['id'] if dude_data['id'] == session_id
          end
          current_dude
        end

        def session_ids
          windows = cache_store.instance_variable_get(:@windows)
          windows.each_value.flat_map { |window| window[:costs].keys }.uniq
        end

        def band_color(ratio, active_count)
          Dude::Transcript::Band.new(ratio, active_count).color
        end
      end
    end
  end
end
