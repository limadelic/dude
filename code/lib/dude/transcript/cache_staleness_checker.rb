require 'json'
require_relative '../files'

module Dude
  module Transcript
    class CacheStalenessChecker
      def initialize(cache_path, files: Files)
        @cache_path = cache_path
        @files = files
      end

      def stale?
        return true if changed?

        false
      rescue StandardError
        true
      end

      private

      def changed?
        text = @files.read(@cache_path, encoding: Encoding::UTF_8)
        cache_data = JSON.parse(text)
        cache_data['files'].any? do |file_path, (mtime, offset)|
          file_changed?(file_path, mtime, offset)
        end
      end

      def file_changed?(file_path, cached_mtime, cached_offset)
        stat = @files.stat(file_path)
        stat.mtime.to_i != cached_mtime || stat.size > cached_offset
      rescue Errno::ENOENT
        false
      end
    end
  end
end
