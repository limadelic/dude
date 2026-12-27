module Dude
  module Transcript
    class SessionIdExtractor
      def call(path)
        if path.include?('/subagents/')
          parent_id(path)
        else
          own_id(path)
        end
      end

      private

      def parent_id(path)
        parts = path.split('/')
        subagents_index = parts.index('subagents')
        return nil unless subagents_index && subagents_index > 0

        parts[subagents_index - 1]
      end

      def own_id(path)
        File.basename(path, '.jsonl')
      end
    end
  end
end
