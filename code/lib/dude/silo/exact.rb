require_relative 'parentage'

module Dude
  module Silo
    class Exact
      def initialize(roster, names = roster.keys)
        @roster = roster
        @names = names
        @parentage = Parentage.new(roster)
      end

      LABELS = { 'silo' => 'dude' }

      def self.abort_missing(type, name)
        abort "no #{LABELS.fetch(type, type)} named #{name}"
      end

      def verify!(type, name)
        self.class.abort_missing(type, name) unless known?(type, name)
      end

      private

      def known?(type, name)
        return fork?(name) if type == 'fork'

        @roster.any? do |silo, data|
          data['type'] == type && @parentage.named?(silo, name, false)
        end
      end

      def fork?(name)
        @names.any? { |silo| @parentage.fork_named?(silo, name) }
      end
    end
  end
end
