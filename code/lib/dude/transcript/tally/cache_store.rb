require 'json'
require 'fileutils'
require_relative 'cache'

module Dude
  module Transcript
    module Tally
      class CacheStore
        DEFAULT_PATH = '~/.claude/dude/usage_cache.json'

        def initialize(path = nil)
          @path = path || File.expand_path(DEFAULT_PATH)
        end

        def load(price_table)
          cache = Cache.new(price_table)
          cache.from_h(JSON.load_file(@path)) if File.exist?(@path)
          cache
        rescue JSON::ParserError, StandardError
          Cache.new(price_table)
        end

        def save(cache)
          data = cache.to_h
          temp_path = @path + ".tmp.#{$$}"

          FileUtils.mkdir_p(File.dirname(@path))
          File.write(temp_path, JSON.generate(data))
          File.rename(temp_path, @path)
        end
      end
    end
  end
end
