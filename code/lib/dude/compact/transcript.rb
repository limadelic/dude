require_relative 'transcript/error'

module Dude
  class Compact
    class Transcript
      def initialize(session_id, root: File.join(Dir.home, '.claude/projects'))
        @session_id = session_id
        @root = root
      end

      def find
        paths = Dir.glob(File.join(@root, '*', "#{@session_id}.jsonl"))
        raise Error, none_message if paths.empty?
        raise Error, two_message(paths) if paths.size > 1

        paths.first
      end

      private

      def none_message
        "compact error: no transcript for #{@session_id}"
      end

      def two_message(paths)
        "compact error: two transcripts for #{@session_id}: #{paths.join(', ')}"
      end
    end
  end
end
