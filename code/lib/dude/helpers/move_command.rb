require_relative '../dom/move'
require_relative '../dom/sort'
require_relative '../dom/store'
require_relative '../name'
require_relative '../sentence'
require_relative '../dudes/rename'
require_relative '../dudes/unfork'
require_relative '../dudes/home_move'
require_relative '../dudes/roster'
require_relative 'targets'
require_relative 'usage'

module Dude
  module Helpers
    class MoveCommand
      include Usage

      SHAPES = [
        ['dom', :name, 'fork', :name], ['dom', :name],
        [:name, 'dom', :name], [:name], []
      ]

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
        @typed = @sentence.words
        @dom = into? ? @typed.last : target(@typed)
      end

      def call
        refuse_everybody(@sentence.terms)
        return needs_name('mv') if @sentence.terms.empty?
        return rename_into if into?
        return rename unless dom?

        move_all
      end

      private

      def into? = @typed.size == 3 && @typed[1] == 'dom'

      def rename_into
        return usage unless Dude::Name.good?(@typed.first)

        dudes = Targets.new(@words, @registry).call
        checked(dudes)
        dude = renamed(dudes.first)
        Dude::Dom::Sort.new(@dom).call if move(homed(dude))
      end

      def checked(dudes)
        Dude::Dom::Store.new(@registry).open!(@dom)
        Dude::Dudes::Rename.new(dudes, @typed.first, @registry).check
        dudes.each { |dude| check(dude, []) }
      end

      def homed(dude)
        @registry = Dude::Transcript::DudeRegistry.new.tap(&:load)
        Dude::Dudes::HomeMove.new(dude.name, @dom, @registry).call
        dude
      end

      def renamed(dude)
        unfork = Dude::Dudes::Unfork.new(
          dude.name, @typed.first, @dom, @registry
        )
        Dude::Dudes::Rename.new([dude], @typed.first, @registry).write
        unfork.call
        MoveTarget.new(@typed.first, dude.id, dude.dom)
      end

      def move_all
        Dude::Dom::Store.new(@registry).open!(@dom)
        dudes = Targets.new(@words, @registry).call
        dudes.each { |dude| check(dude, []) }
        moved = dudes.select { |dude| move(dude) }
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
        return if moved.include?(dude.name)
        return puts("#{dude.name} is in #{@dom} already") if dude.dom == @dom

        transfer(dude)
        forks(dude).each { |fork| move(fork) }
        true
      end

      def check(dude, seen)
        return if seen.include?(dude.name) || dude.dom == @dom

        seen << dude.name
        Dude::Dom::Move.new(@dom, dude.name).check
        forks(dude).each { |fork| check(fork, seen) }
      end

      def transfer(dude)
        moved << dude.name
        Dude::Dom::Move.new(@dom, dude.name).call
        set_row(dude.name)
        puts "moved #{dude.name}: #{label(dude.dom)} → #{label(@dom)}"
      end

      def moved = @moved ||= []

      def forks(dude)
        @registry.roster.filter_map do |name, row|
          next unless row['parent'] == dude.name && row['dom'] == dude.dom
          next if row['removed']

          MoveTarget.new(name, row['id'], row['dom'])
        end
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
