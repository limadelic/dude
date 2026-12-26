require 'json'
require 'fileutils'
require_relative 'download'

module Dude
  module Guide
    class Saved
      PATH = '~/.claude/dude/guide.json'
      LIMIT = 6 * Download::BYTES

      Copy = Struct.new(:text, :etag, :at)

      def initialize(path = nil)
        @path = path || File.expand_path(PATH)
      end

      def read
        return unless File.file?(@path) && File.size(@path) <= LIMIT

        copy(parse(File.binread(@path)))
      rescue StandardError
        nil
      end

      def write(page, at = Time.now.to_i)
        temp = "#{@path}.tmp.#{$$}.#{Thread.current.object_id}"
        swap(temp, dump(page, at))
      rescue StandardError
        FileUtils.rm_f(temp)
        nil
      end

      private

      def swap(temp, text)
        FileUtils.mkdir_p(File.dirname(@path))
        File.write(temp, text)
        File.rename(temp, @path)
      end

      def parse(bytes)
        text = bytes.force_encoding(Encoding::UTF_8)
        JSON.parse(text) if text.valid_encoding?
      end

      def dump(page, at)
        JSON.generate(text: page.text, etag: page.etag, at: at)
      end

      def copy(data)
        return unless data.is_a?(Hash)
        return unless data['text'].is_a?(String) && data['at'].is_a?(Integer)
        return if data['text'].bytesize > Download::BYTES

        Copy.new(data['text'], data['etag'], data['at'])
      end
    end
  end
end
