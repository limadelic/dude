require 'eli/config/sections'

Elint = Eli unless defined?(Elint)

module Dude
  module Claude
    class Titles
      include Elint
      include Config

      def self.names = Sections.local.names

      def self.numbered?(name)
        return true unless names.include?(name)

        !Sections.local.bullets(name).nil?
      end
    end
  end
end
