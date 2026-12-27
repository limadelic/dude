require 'json'

module Dude
  module Loops
    class Jobs
      def states
        Dir.glob("#{claude}/jobs/*/state.json").map do |path|
          [File.dirname(path), JSON.parse(File.read(path))]
        end
      end

      def carry(dir) = lines("#{dir}/parent-transcript.jsonl")

      def transcript(id)
        id ? lines("#{claude}/projects/*/#{id}.jsonl") : []
      end

      private

      def claude = "#{Dir.home}/.claude"

      def lines(pattern)
        path = Dir.glob(pattern).first
        path ? File.foreach(path).to_a : []
      end
    end
  end
end
