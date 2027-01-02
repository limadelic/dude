require_relative '../../grammar/sentence'
require_relative '../../../local/key/key_set'
require_relative '../../../local/gate/right'
require_relative '../../../local/block'
require_relative '../../../local/resolver'
require_relative '../../../files'
require_relative '../../../dudes/no_dude'
require_relative '../../../local/caller_local'
require_relative '../../target/selection'
require_relative '../../../terminal'
require_relative '../../../env'
require_relative '../usage'

module Dude
  module Interface
    module Commands
      module Notes
        class LocalSet
          Grammar = Interface::Grammar
          CallerLocal = Local::CallerLocal
          Selection = Interface::Target::Selection
          NoDude = Dudes::NoDude
          include Grammar
          include Local
          include Usage
          NAMED = Filters::NAMED
          KeySet = Local::Key::KeySet
          Right = Local::Gate::Right
          NO_FOLDER = Block::NO_FOLDER
          ROOT = Resolver::ROOT

          RILEY_CUT = 'the riley is not cut, ' \
                      'change it with: dude set riley WORDS'

          def initialize(words, registry, own: CallerLocal.new(registry))
            @words = words
            @registry = registry
            @own = own
            @sentence = Sentence.new(words)
          end

          def call
            raise Refusal, RILEY_CUT if key.downcase == 'riley' && cut?

            check_name
            right = Right.new(@own, name)
            raise Refusal, right.reason if right.refused?

            write
          end

          private

          def value = cut? ? nil : text

          def cut? = @sentence.words.size == 3 && @sentence.words.last == 'off'

          def check_name
            no_dude(named_word) if named? && !name
          end

          def key
            word = @sentence.words[1].delete_suffix(':')
            word.downcase == 'riley' ? 'riley' : word
          end

          def text = @sentence.words.drop(2).join(' ')

          def name = @name ||= named? ? named : @own.name

          def named? = @sentence.terms.any? { _1.kind == NAMED }

          def named_word = @sentence.terms.find { _1.kind == NAMED }.name

          def named = one(Selection.new(@words, @registry).dude_names)

          def one(names)
            raise Refusal, MANY if names.size > 1

            names.first
          end

          def write
            file = path
            Terminal.puts Env.tilde(file) unless name
            KeySet.new(file, key, value).call
          end

          def path
            file = name ? named_path : folder_path
            Files.exist?(file) ? file : create(file)
          end

          def create(file)
            raise Refusal, NO_FOLDER if cut?

            Files.mkdir_p(File.dirname(file))
            Files.write(file, '')
            file
          end

          def named_path
            Resolver.path_of(name) || no_dude(name)
          end

          def folder_path = @own.path || File.join(Env.here, ROOT)

          def no_dude(word) = raise(NoDude, "no dude named #{word}")
        end
      end
    end
  end
end
