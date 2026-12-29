require_relative '../../terminal'
require_relative '../../dom/store'
require_relative '../../grammar/sentence'
require_relative '../../dudes/lists/list'

module Dude
  module Helpers
    module Views
      class DonView
        include Grammar

        def initialize(words, registry)
          @words = words
          @registry = registry
        end

        def call
          Dom.store(@registry).verify!(name)
          Terminal.puts Dudes.list.dons(name)
        end

        private

        def name = Sentence.new(@words).terms.first.name
      end
    end
  end
end
