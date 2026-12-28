require 'json'
require_relative '../env'
require_relative '../files'

module Dude
  module Loops
    class Jobs
      def states
        Files.glob("#{claude}/jobs/*/state.json").map do |path|
          [File.dirname(path), JSON.parse(Files.read(path))]
        end
      end

      def carry(dir) = lines("#{dir}/parent-transcript.jsonl")

      def transcript(id)
        id ? lines("#{claude}/projects/*/#{id}.jsonl") : []
      end

      private

      def claude = Env.claude

      def lines(pattern)
        path = Files.glob(pattern).first
        path ? Files.foreach(path) : []
      end
    end
  end
end
