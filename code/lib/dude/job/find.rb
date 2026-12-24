require 'json'

module Dude
  module Job
    class Find
      def initialize(key, value)
        @key = key
        @value = value
      end

      def call
        Dir.glob("#{Dir.home}/.claude/jobs/*/state.json").find do |path|
          JSON.parse(File.read(path))[@key] == @value
        end
      end
    end
  end
end
