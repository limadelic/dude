require_relative '../../grammar/sentence'
require_relative '../../dudes/lists/known'
require_relative '../../dudes/lists/selector'
require_relative '../../dudes/roster'

module Dude
  module Helpers
    module Power
      class DropStruck
        include Grammar
        Lists = Dudes::Lists
        include Lists
        Roster = Dudes::Roster

        def initialize(words, registry)
          @registry = registry
          @sentence = Sentence.new(words)
          @names = Selector.new(@sentence.terms).dudes
        end

        def call
          return unless only_struck?

          @names.each { |name| drop(name) }
          @names
        end

        private

        def only_struck?
          @names.any? && @names.size == @sentence.terms.size &&
            @sentence.words.empty? && (@names - hidden).empty?
        end

        def hidden = Known.new(@registry).hidden

        def drop(name)
          forks(name).each { |fork| Roster.new.drop('dudes', fork) }
          Roster.new.drop('dudes', name)
        end

        def forks(name)
          @registry.removed_rows.select { |_, row| row['parent'] == name }.keys
        end
      end
    end
  end
end
