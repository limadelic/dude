require_relative '../sentence'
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
        return usage unless solo_of_dom?

        store.verify!(dom_name)
        Dude::Silo::Creation.new(name, dom, @registry).call
      end

      private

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
