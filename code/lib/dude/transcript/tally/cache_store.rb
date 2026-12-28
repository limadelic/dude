require 'json'
require_relative 'cache'
require_relative '../../files'

module Dude
  module Transcript
    def self.cache_store(...) = Tally.cache_store(...)

    module Tally
      def self.cache_store(...) = CacheStore.new(...)

      class CacheStore
        DEFAULT_PATH = '~/.claude/dude/usage_cache.json'

        def initialize(path = nil)
          @path = path || File.expand_path(DEFAULT_PATH)
        end

        def load(price_table)
          cache = Cache.new(price_table)
          cache.from_h(read)
          cache
        rescue JSON::ParserError, SystemCallError
          Cache.new(price_table)
        end

        def save(cache)
          Files.save(@path, cache.to_h)
        end

        private

        def read
          JSON.parse(Files.read(@path, encoding: Encoding::UTF_8))
        end
      end
    end
  end
end
