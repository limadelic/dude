require 'json'
require 'time'

module Dude
  module StatusLine
    module Spend
      class SpendCache
        TTL_SECONDS = 300

        def initialize(cache_path = nil)
          default_path = '~/.claude/.spend-cache.json'
          @cache_path = cache_path || File.expand_path(default_path)
        end

        def fetch
          return read_cache if cache_fresh?

          usage = yield || last_good
          write_cache(usage)
          usage
        end

        def saved = read_cache

        private

        def last_good
          read_cache || { spend: nil, limit: nil }
        end

        def cache_fresh?
          return false unless File.exist?(@cache_path)

          cache_age < TTL_SECONDS
        rescue StandardError
          false
        end

        def read_cache
          cached = JSON.parse(File.read(@cache_path))
          { spend: cached['spend'], limit: cached['limit'] }
        rescue StandardError
          nil
        end

        def write_cache(usage)
          cache_data = {
            'updated_at' => Time.now.iso8601,
            'spend' => usage[:spend],
            'limit' => usage[:limit]
          }
          File.write(@cache_path, JSON.generate(cache_data))
        rescue StandardError
          nil
        end

        def cache_age
          cached = JSON.parse(File.read(@cache_path))
          updated_at = Time.iso8601(cached['updated_at'])
          Time.now - updated_at
        end
      end
    end
  end
end
