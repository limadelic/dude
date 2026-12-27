require 'json'
require 'fileutils'
require_relative 'cache'

module Dude
  module Transcript
    module Tally
      class CacheStore
        DEFAULT_PATH = '~/.claude/dude/usage_cache.json'

        def initialize(path = nil, files: File, tools: FileUtils)
          @path = path || File.expand_path(DEFAULT_PATH)
          @files = files
          @tools = tools
        end

        def load(price_table)
          cache = Cache.new(price_table)
          cache.from_h(read) if @files.exist?(@path)
          cache
        rescue StandardError
          Cache.new(price_table)
        end

        def save(cache)
          data = cache.to_h
          temp_path = @path + ".tmp.#{$$}"

          @tools.mkdir_p(File.dirname(@path))
          @files.write(temp_path, JSON.generate(data))
          @files.rename(temp_path, @path)
        end

        private

        def read
          JSON.parse(@files.read(@path, encoding: Encoding::UTF_8))
        end
      end
    end
  end
end
