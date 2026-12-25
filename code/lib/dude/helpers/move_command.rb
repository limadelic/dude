require_relative '../dom/move'
require_relative '../dom/sort'
require_relative '../dom/store'
require_relative '../name'
require_relative '../sentence'
require_relative '../dudes/rename'
require_relative '../dudes/roster'
require_relative 'targets'
require_relative 'usage'

module Dude
  module Helpers
    class MoveCommand
      include Usage

      SHAPES = [['dom', :name, 'fork', :name], ['dom', :name], [:name], []]

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
        @typed = @sentence.words
        @dom = target(@typed)
      end

      def call
        refuse_everybody(@sentence.terms)
        return needs_name('mv') if @sentence.terms.empty?
        return rename unless dom?

        Dude::Dom::Store.new(@registry).open!(@dom)
        move_all
      end

      private

      def move_all
        moved = Targets.new(@words, @registry).call.select { |dude| move(dude) }
        Dude::Dom::Sort.new(@dom).call if moved.any?
      end

      def dom?
        @typed.first == 'dom' || Dude::Dom::Store.new(@registry).known?(@dom)
      end

      def rename
        return usage unless Dude::Name.good?(@dom)

        dudes = Targets.new(@words, @registry).call
        Dude::Dudes::Rename.new(dudes, @dom, @registry).call
      end

      def target(words)
        return words.join(' ') unless words.first == 'dom'

        words.drop(1).map { |word| word == 'fork' ? '⑂' : word }.join(' ')
      end

      def move(dude)
        return puts("#{dude.name} is in #{@dom} already") if dude.dom == @dom

        Dude::Dom::Move.new(@dom, dude.name).call
        set_row(dude.name)
        puts "moved #{dude.name}: #{label(dude.dom)} → #{label(@dom)}"
        true
      end

      def set_row(name)
        return unless @registry.roster.key?(name)

        Dude::Dudes::Roster.new.move('silos', name, @dom)
      end

      def label(dom)
        return 'no dom' unless dom

        @registry.doms.dig(dom, 'label').to_s.delete_prefix('~/')
      end
    end
  end
end
