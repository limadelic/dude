require_relative '../../grammar/sentence'
require_relative '../../local/key/key_edit'
require_relative '../../local/gate/refusal'
require_relative '../../local/block'
require_relative '../../homes'
require_relative '../../local/resolver'
require_relative '../../local/text'
require_relative '../../refusal'
require_relative '../caller_local'
require_relative '../selection'
require_relative '../../terminal'

module Dude
  module Helpers
    module Notes
      def self.local_edit(...) = LocalEdit.new(...)

      class LocalEdit
        include Grammar
        include Local
        KeyEdit = Local::Key::KeyEdit
        GateRefusal = Local::Gate::Refusal
        NO_SESSION = Block::NO_SESSION

        RILEY = 'only the human writes the riley'

        def initialize(words, registry, own: CallerLocal.new(registry))
          @words = words
          @registry = registry
          @own = own
          @sentence = Sentence.new(words)
        end

        def call
          raise Refusal, RILEY if key.downcase == 'riley'

          check_name
          Terminal.abort NO_SESSION unless name
          raise Refusal, refusal if refused?

          KeyEdit.new(path, key, value).call
        end

        private

        def value = cut? ? nil : text

        def cut? = @sentence.words.size == 3 && @sentence.words.last == 'off'

        def check_name
          raise Refusal, "no dude named #{named_word}" if named? && !name
        end

        def key = @sentence.words[1].delete_suffix(':')

        def text = @sentence.words.drop(2).join(' ')

        def name = @name ||= named? ? named : @own.name

        def named? = @sentence.terms.any? { _1.kind == Filters.named }

        def named_word = @sentence.terms.find { _1.kind == Filters.named }.name

        def named = Selection.new(@words, @registry).dude_names.first

        def refused? = @own.name && @own.name != name

        def refusal
          own = @own.path && Homes.tilde(@own.path)
          GateRefusal.new(own, nil).reason
        end

        def path
          found = Resolver.path_of(name)
          return found if found && Text.exist?(found)

          raise Refusal, Block.missing(name)
        end
      end
    end
  end
end
