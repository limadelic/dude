require 'json'

module Dude
  module Job
    class Find
      def self.session(id)
        new('sessionId', id).call || new('resumeSessionId', id).call
      end

      def self.among(jobs, id)
        jobs.find { |job| job[:sessionId] == id } ||
          jobs.find { |job| job[:resumeSessionId] == id }
      end

      def initialize(key, value)
        @key = key
        @value = value
      end

      def call
        return unless @value

        Dir.glob("#{Dir.home}/.claude/jobs/*/state.json").find do |path|
          match?(path)
        end
      end

      def match?(path)
        JSON.parse(File.read(path))[@key] == @value
      rescue JSON::ParserError, SystemCallError
        false
      end
    end
  end
end
