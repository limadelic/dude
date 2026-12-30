require_relative '../../transcript/tally/cache_store'
require_relative '../../dudes/roster/reader'
require_relative '../../dudes/roster/current'
require_relative '../../transcript/dude_usage'
require_relative '../../transcript/band'
require_relative '../../transcript/cache_staleness_checker'
require_relative '../price_table'

module Dude
  module StatusLine
    module Bands
      class WindowBand
        include Transcript
        CacheStore = Tally::CacheStore
        Current = Dudes::Roster::Current
        Reader = Dudes::Roster::Reader

        def initialize(session_data, window:, cache: nil, registry: nil,
          staleness: CacheStalenessChecker.new(CacheStore.cache_path))
          @session = session_data
          @window = window
          @cache = cache
          @registry = registry
          @staleness = staleness
        end

        def call
          return nil if stale?

          band_of(current_dude)
        end

        def list_data
          return nil if stale?

          [dude_usage, registry]
        end

        private

        def stale?
          @staleness.stale?
        end

        def band_of(dude_id)
          usage = dude_usage
          ratio = usage.ratio(dude_id)
          band_color(ratio, usage.active_count)
        end

        def current_dude
          @current_dude ||=
            Current.new(registry).call(
              session_name: @session['session_name'],
              customTitle: @session['customTitle'],
              agentName: @session['agentName']
            )
        end

        protected

        def registry
          @registry ||= Reader.new.tap(&:load)
        end

        def dude_usage
          @dude_usage ||= DudeUsage.new(
            cache_store, dude_map, @window
          )
        end

        private

        def cache_store
          @cache ||= CacheStore.new.load(price_table)
        end

        def price_table
          @price_table ||= PriceTable.new
        end

        def dude_map
          roster = registry.roster

          cache_store.session_ids.each_with_object({}) do |session_id, map|
            dude_id = dude_for(session_id, roster)
            map[session_id] = dude_id if dude_id
          end
        end

        def dude_for(session_id, roster)
          roster.each_value do |dude_data|
            return dude_data['id'] if dude_data['id'] == session_id
          end
          current_dude
        end

        def band_color(ratio, active_count)
          Band.new(ratio, active_count).color
        end
      end
    end
  end
end
