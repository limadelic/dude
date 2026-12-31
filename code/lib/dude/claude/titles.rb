require 'eli/config/sections'

Elint = Eli unless defined?(Elint)

module Dude
  module Claude
    class Titles
      include Elint
      include Config

      def self.names = Sections.local.names
    end
  end
end
