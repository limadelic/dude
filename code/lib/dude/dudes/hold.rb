require 'json'
require_relative '../job/find'

module Dude
  module Dudes
    class Hold
      BYPASS = 'bypassPermissions'
      FLAG = '--dangerously-skip-permissions'

      def initialize(name, out)
        @name = name
        @out = out
      end

      def held?
        sender = sender_mode
        job = state
        return false unless sender && job

        (sender == BYPASS) != bypass?(job)
      end

      private

      def sender_mode
        JSON.parse(@out.lines.first.to_s)['permissionMode']
      rescue JSON::ParserError
        nil
      end

      def state
        path = Job::Find.new('name', @name).call
        path && JSON.parse(File.read(path))
      rescue JSON::ParserError
        nil
      end

      def bypass?(job) = Array(job['respawnFlags']).include?(FLAG)
    end
  end
end
