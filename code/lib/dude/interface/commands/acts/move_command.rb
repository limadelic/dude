require_relative '../../grammar/name'
require_relative '../../grammar/sentence'
require_relative '../usage'
require_relative 'crew'
require_relative 'kit'

module Dude
  module Interface
    module Commands
      module Acts
        class MoveCommand
          Grammar = Interface::Grammar
          include Usage
          include Grammar

          SHAPES = [
            ['dom', :name, 'fork', :name], ['dom', :name],
            [:name, 'dom', :name], [:name], []
          ]

          def self.shapes = SHAPES

          def initialize(
            words, registry, crew = Crew.new(registry, Kit.new(words))
          )
            @sentence = Sentence.new(words)
            @typed = @sentence.words
            @dom = into? ? @typed.last : target(@typed)
            @crew = crew
          end

          def call
            needs_one(@sentence.terms)
            return needs_name('mv') if @sentence.terms.empty?
            return rename_into(@typed.first) if into?
            return rename(@dom) unless dom?

            move
          end

          private

          def into? = @typed.size == 3 && @typed[1] == 'dom'

          def dom? = @typed.first == 'dom' || @crew.known?(@dom)

          def rename_into(name)
            return usage unless Name.good?(name)

            dudes = @crew.dudes
            @crew.open!(@dom)
            check_name(dudes, name)
            enter(ready(dudes).first, name)
          end

          def enter(dude, name)
            @crew.rename([dude], name, unforked(dude, name, @dom))
            @crew.move([@crew.rehome(dude, name, @dom)], @dom)
          end

          def rename(name)
            return usage unless Name.good?(name)

            dudes = @crew.dudes
            check_name(dudes, name)
            @crew.takeover
            rename_all(dudes, name)
          end

          def rename_all(dudes, name)
            dude = dudes.first
            solos = unforked(dude, name, dude.dom)
            @crew.rename(dudes, name, solos)
            settle(dude, name) unless solos.empty?
          end

          def settle(dude, name)
            moved = @crew.rehome(dude, name, dude.dom)
            @crew.settle(moved) if dude.dom
          end

          def check_name(dudes, name)
            @crew.free!(dudes, name)
            @crew.label(dudes.first.dom) if dudes.first.dom
          end

          def unforked(dude, name, dom)
            return {} if name.include?('⑂') || !@crew.fork?(dude)

            { dude.name => @crew.unfork(dude, name, dom) }
          end

          def move
            @crew.open!(@dom)
            @crew.move(ready(@crew.dudes), @dom)
          end

          def ready(dudes)
            @crew.label(@dom)
            @crew.check(dudes, @dom)
            @crew.takeover
            dudes
          end

          def target(words)
            return words.join(' ') unless words.first == 'dom'

            words.drop(1).map { |word| word == 'fork' ? '⑂' : word }.join(' ')
          end
        end
      end
    end
  end
end
