require 'json'
require_relative '../env'
require_relative '../files'
require_relative 'job/state_file'

module Dude
  module Claude
    class Jobs
      StateFile = Job::StateFile

      def states
        StateFile.paths.map do |path|
          [File.dirname(path), JSON.parse(Files.read(path))]
        end
      end

      def carry(dir) = lines("#{dir}/parent-transcript.jsonl")

      def transcript(id)
        id ? lines("#{Env.claude}/projects/*/#{id}.jsonl") : []
      end

      private

      def lines(pattern)
        path = Files.glob(pattern).first
        path ? Files.foreach(path) : []
      end
    end
  end
end
