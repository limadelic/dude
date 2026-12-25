require 'thor'
require 'json'
require_relative '../pubs/dudes'

module Dude
  module Helpers
    class DudesCommand < Thor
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
