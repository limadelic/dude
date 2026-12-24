require 'thor'
require 'json'
require_relative '../dudes/dudes'

module Dude
  module Helpers
    class DudesCommand < Thor
      desc "list", "List all dudes"
      def list
        require 'json'
        require_relative '../dudes/dudes'
        puts JSON.generate(dudes.all.map(&:to_h))
      end

      private

      def dudes
        @dudes ||= Dude::Dudes::Dudes.new
      end
    end
  end
end
