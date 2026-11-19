require 'json'
require_relative 'transcript/error'
require_relative 'turn'

module Dude
  class Compact
    class Transcript
      def initialize(session_id = nil, path: nil,
        root: File.join(Dir.home, '.claude/projects'))
        @session_id = session_id
        @root = root
        @path = path
      end

      def find
        return @path if @path

        paths = real_paths
        raise Error, none_message if paths.empty?
        raise Error, two_message(paths) if paths.size > 1

        paths.first
      end

      def turns
        File.foreach(find).each_with_object([]) do |line, asks|
          turn = parse(line)
          asks << turn if turn&.ask?
        end
      end

      private

      def real_paths
        Dir.glob(File.join(@root, "*", "#{@session_id}.jsonl"))
          .map { |path| File.realpath(path) }
          .uniq
      end

      def parse(line)
        Turn.new(JSON.parse(line))
      rescue JSON::ParserError
        nil
      end

      def none_message
        "compact error: no transcript for #{@session_id}"
      end

      def two_message(paths)
        "compact error: two transcripts for #{@session_id}: #{paths.join(', ')}"
      end
    end
  end
end
