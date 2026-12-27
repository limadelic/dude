require_relative '../../grammar/sentence'
require_relative '../../dudes/lists/known'
require_relative '../../dudes/lists/selector'
require_relative '../../dudes/roster'

module Dude
  module Helpers
    module Power
      class DropStruck
        def initialize(words, registry)
          @registry = registry
          @sentence = Dude::Grammar::Sentence.new(words)
          @names = Dude::Dudes::Lists::Selector.new(@sentence.terms).dudes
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

        def hidden = Dude::Dudes::Lists::Known.new(@registry).hidden

        def drop(name)
          forks(name).each { |fork| roster.drop('silos', fork) }
          roster.drop('silos', name)
        end

        def forks(name)
          @registry.removed_rows.select { |_, row| row['parent'] == name }.keys
        end

        def roster = Dude::Dudes::Roster.new
      end
    end
  end
end
