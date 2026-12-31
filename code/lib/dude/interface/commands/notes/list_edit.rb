require_relative '../../../local/section/no_number'
require_relative '../../grammar/sentence'
require_relative '../../target/selection'
require_relative '../../../local/caller_local'
require_relative '../../../local/gate/right'
require_relative '../../../local/section/item_edit'
require_relative '../../../local/body'
require_relative '../../../local/block'
require_relative '../../../local/resolver'
require_relative '../../../local/recap/lock'
require_relative '../../../local/text'
require_relative '../../../files'
require_relative '../../../refusal'
require_relative '../../../dudes/no_dude'
require_relative '../../../terminal'
require_relative '../../../env'

module Dude
  module Interface
    module Commands
      module Notes
        class ListEdit
          Grammar = Interface::Grammar
          CallerLocal = Local::CallerLocal
          Selection = Interface::Target::Selection
          Right = Local::Gate::Right
          LocalSection = Local::Section
          ItemEdit = LocalSection::ItemEdit
          NoNumber = LocalSection::NoNumber
          Lock = Local::Recap::Lock
          Body = Local::Body
          Text = Local::Text
          Resolver = Local::Resolver
          NoDude = Dudes::NoDude
          NO_FOLDER = Local::Block::NO_FOLDER
          NAMED = Filters::NAMED
          include Grammar

          ONE_NAME = 'name one dude, try: dude NAME todos rm 1'
          RILEY = 'riley cannot be numbered, ' \
                  'change it with: dude set riley WORDS'

          def initialize(words, registry, own: CallerLocal.new(registry))
            @words = words
            @registry = registry
            @own = own
            @sentence = Sentence.new(words)
          end

          def call
            refuse
            right = Right.new(@own, name)
            raise Refusal, right.reason if right.refused?

            edit(path)
          end

          private

          def refuse
            raise Refusal, unnumbered if unnumbered?
            raise Refusal, NoNumber.text(@sentence.command) if numbers.empty?
            raise Refusal, ONE_NAME unless one_name?
          end

          def unnumbered? = !Body.numbered?(@sentence.command)

          def unnumbered
            name = @sentence.command
            return RILEY if name == 'riley'

            "#{name} cannot be numbered, cut a line with: dude set KEY off"
          end

          def edit(file)
            Lock.new(Lock.key(file)).call do
              Files.write(file, updated(item_of(file)))
            end
            Terminal.puts Env.tilde(file) unless name
          end

          def item_of(file)
            item = ItemEdit.new(Text.read(file), heading)
            gone = item.missing(numbers)
            raise Refusal, "no item #{gone} in #{heading}" if gone

            item
          end

          def updated(item)
            cut? ? item.cut(numbers) : item.change(numbers.first, wording)
          end

          def cut? = @sentence.words.first == 'rm'

          def numbers
            return @sentence.words.drop(1).map(&:to_i) if cut?

            [@sentence.words[1].to_i]
          end

          def wording = @sentence.words.drop(2).join(' ')

          def heading = Body.heading(@sentence.command)

          def name = @name ||= named? ? named : @own.name

          def named? = @sentence.terms.any? { |term| term.kind == NAMED }

          def one_name?
            @sentence.terms.empty? || @sentence.terms.map(&:kind) == [NAMED]
          end

          def named = Selection.new(@words, @registry).dude_names.first

          def path
            return named_path if named?

            @own.path || raise(Refusal, NO_FOLDER)
          end

          def named_path
            Resolver.path_of(name) || raise(NoDude, "no dude named #{name}")
          end
        end
      end
    end
  end
end
