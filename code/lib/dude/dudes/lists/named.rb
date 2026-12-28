require_relative 'selector'
require_relative '../../refusal'

module Dude
  module Dudes
    def self.named(...) = Lists.named(...)

    module Lists
      def self.named(...) = Named.new(...)

      class Named
        def initialize(terms, registry)
          @selector = Selector.new(terms)
          @registry = registry
        end

        def refuse
          name = forks.first
          raise Refusal, "#{name} is a fork" if name
        end

        private

        def forks
          (@selector.dudes + groups).select { |name| parentage.fork?(name) }
        end

        def groups
          @registry.known_rows.keys.select do |name|
            @selector.groups.any? { |group| parentage.fork_named?(name, group) }
          end
        end

        def parentage = @registry.parentage
      end
    end
  end
end
