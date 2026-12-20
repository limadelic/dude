require_relative '../sentence'
require_relative '../dom/creation'
require_relative '../dom/store'
require_relative '../silo/creation'

module Dude
  module Helpers
    class NewCommand
      USAGE = 'Usage: dude FILTERS [COMMAND]'

      def initialize(words, registry)
        @registry = registry
        @sentence = Dude::Sentence.new(words)
      end

      def call
        return dom_creation.call if new_dom?
        return usage unless solo_of_dom?

        store.verify!(dom_name)
        Dude::Silo::Creation.new(name, dom, @registry).call
      end

      private

      def new_dom?
        @sentence.words.first == 'dom' && @sentence.terms.empty? &&
          @sentence.words.size == 3 && fork_free?
      end

      def fork_free? = !@sentence.words.join.include?(Dude::Sentence::JOIN)

      def dom_creation
        name, emoji = @sentence.words.drop(1)
        Dude::Dom::Creation.new(name, emoji, @registry)
      end

      def solo_of_dom?
        @sentence.words.first == 'solo' && plain_dom?
      end

      def plain_dom?
        terms = @sentence.terms
        terms.one? && terms.first.kind == 'dom' && !terms.first.minus?
      end

      def name = @sentence.words.drop(1).join(' ')

      def dom_name = @sentence.terms.first.name

      def dom = store.load.find { |entry| entry['name'] == dom_name }

      def store = Dude::Dom::Store.new(@registry)

      def usage
        warn USAGE
        exit 1
      end
    end
  end
end
