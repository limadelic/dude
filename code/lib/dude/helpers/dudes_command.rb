require_relative 'command'
require 'json'
require_relative '../pubs/dudes'

module Dude
  module Helpers
    class DudesCommand < Command
      def self.group = 'dudes'

      def self.handle_no_command_error(*)
        abort('dudes takes no name')
      end

      desc "list", "List all dudes"
      def list
        require 'json'
        require_relative '../pubs/dudes'
        puts JSON.generate(dudes.all.map(&:to_h))
      end

      private

      def dudes
        @dudes ||= Dude::Pubs::Dudes.new
      end
    end
  end
end
