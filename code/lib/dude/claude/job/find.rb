require_relative '../../env'
require_relative '../../files'

module Dude
  module Claude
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

          Files.glob("#{Env.claude}/jobs/*/state.json").find do |path|
            match?(path)
          end
        end

        def match?(path)
          data = Files.data(Files.text(path))
          !data.nil? && data[@key] == @value
        end
      end
    end
  end
end
