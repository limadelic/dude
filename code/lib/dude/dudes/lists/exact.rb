require_relative '../../filters'
require_relative '../parentage'
require_relative '../../grammar/sentence'
require_relative '../../refusal'

module Dude
  module Dudes
    def self.exact(...) = Lists.exact(...)
    def self.exact_class(...) = Lists.exact_class(...)

    module Lists
      def self.exact(...) = Exact.new(...)
      def self.exact_class = Exact

      class Exact
        def initialize(roster, names = roster.keys)
          @roster = roster
          @names = names
          @parentage = Parentage.new(roster)
        end

        LABELS = { Filters::NAMED => 'dude' }

        def self.refuse(type, name)
          raise Refusal, "no #{LABELS.fetch(type, type)} named #{name}"
        end

        def verify!(type, name)
          self.class.refuse(type, name) unless known?(type, name)
        end

        private

        def known?(type, name)
          return fork?(name) if type == 'fork'

          @roster.any? do |dude, data|
            data['type'] == type && @parentage.named?(dude, name, false)
          end
        end

        def fork?(name)
          @names.any? { |dude| @parentage.fork_named?(dude, name) }
        end
      end
    end
  end
end
