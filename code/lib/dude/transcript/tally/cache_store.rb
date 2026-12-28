require 'json'
require_relative 'cache'
require_relative '../../files'

module Dude
  module Transcript
    module Tally
      class CacheStore
        DEFAULT_PATH = '~/.claude/dude/usage_cache.json'

        def initialize(path = nil, files: Files)
          @path = path || File.expand_path(DEFAULT_PATH)
          @files = files
        end

        def load(price_table)
          cache = Cache.new(price_table)
          cache.from_h(read)
          cache
        rescue JSON::ParserError, SystemCallError
          Cache.new(price_table)
        end

        def save(cache)
          @files.save(@path, cache.to_h)
        end

        private

        def read
          JSON.parse(@files.read(@path, encoding: Encoding::UTF_8))
        end
      end
    end
  end
end
