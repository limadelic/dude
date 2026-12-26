require_relative '../../dom/store'
require_relative '../../sentence'
require_relative '../../dudes/lists/list'

module Dude
  module Helpers
    module Views
      class DonView
        def initialize(words, registry)
          @words = words
          @registry = registry
        end

        def call
          Dude::Dom::Store.new(@registry).verify!(name)
          puts Dude::Dudes::Lists::List.new.dons(name)
        end

        private

        def name = Dude::Sentence.new(@words).terms.first.name
      end
    end
  end
end
