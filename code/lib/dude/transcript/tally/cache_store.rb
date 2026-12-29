require 'json'
require_relative 'cache'
require_relative '../../env'
require_relative '../../files'

module Dude
  module Transcript
    module Tally
      class CacheStore
        def self.cache_path = File.join(Env.claude, 'dude', 'usage_cache.json')

        def initialize(path = nil)
          @path = path || CacheStore.cache_path
        end

        def load(price_table)
          cache = Cache.new(price_table)
          cache.from_h(read)
          cache
        end

        def save(cache)
          Files.save(@path, cache.to_h)
        end

        private

        def read
          Files.data(Files.text(@path, encoding: 'UTF-8')) || {}
        end
      end
    end
  end
end
