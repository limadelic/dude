require_relative 'parentage'

module Dude
  module Silo
    class Exact
      def initialize(roster)
        @roster = roster
        @parentage = Parentage.new(roster)
      end

      def self.abort_missing(type, name)
        abort "no #{type} named #{name}"
      end

      def verify!(type, name)
        self.class.abort_missing(type, name) unless known?(type, name)
      end

      private

      def known?(type, name)
        @roster.any? do |silo, data|
          data['type'] == type && @parentage.named?(silo, name, false)
        end
      end
    end
  end
end
