require 'json'
require_relative '../env'
require_relative '../files'

module Dude
  module Job
    def self.find(...) = Find.new(...)
    def self.find_class = Find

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

        Files.glob("#{Env.claude}/jobs/*/state.json").find do |path|
          match?(path)
        end
      end

      def match?(path)
        text = Files.text(path)
        !text.nil? && JSON.parse(text)[@key] == @value
      rescue JSON::ParserError
        false
      end
    end
  end
end
