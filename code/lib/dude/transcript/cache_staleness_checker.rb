require 'json'
require_relative '../files'

module Dude
  module Transcript
    def self.staleness(...) = CacheStalenessChecker.new(...)

    class CacheStalenessChecker
      def initialize(cache_path)
        @cache_path = cache_path
      end

      def stale?
        return true if changed?

        false
      rescue StandardError
        true
      end

      private

      def changed?
        text = Files.read(@cache_path, encoding: 'UTF-8')
        cache_data = JSON.parse(text)
        cache_data['files'].any? do |file_path, (mtime, offset)|
          file_changed?(file_path, mtime, offset)
        end
      end

      def file_changed?(file_path, cached_mtime, cached_offset)
        stat = Files.seen(file_path)
        return false unless stat

        stat.mtime.to_i != cached_mtime || stat.size > cached_offset
      end
    end
  end
end
