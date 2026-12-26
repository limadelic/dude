require_relative '../../dom/jobs/move'
require_relative '../../dom/jobs/sort'
require_relative '../../dom/store'
require_relative '../../grammar/name'
require_relative '../../grammar/sentence'
require_relative '../../dudes/moves/rename'
require_relative '../../dudes/moves/mv_names'
require_relative '../../dudes/moves/relocate/dom'
require_relative '../../dudes/moves/unfork'
require_relative '../../dudes/moves/relocate/move'
require_relative '../../dudes/roster'
require_relative '../../refusal'
require_relative 'move_check'
require_relative '../targets'
require_relative '../usage'

module Dude
  module Helpers
    module Acts
      class MoveCommand
        include Usage

        SHAPES = [
          ['dom', :name, 'fork', :name], ['dom', :name],
          [:name, 'dom', :name], [:name], []
        ]

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Dude::Grammar::Sentence.new(words)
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
          return usage unless Dude::Grammar::Name.good?(@typed.first)

          dudes = Targets.new(@words, @registry, takeover: false).call
          checked(dudes)
          dude = renamed(ready(dudes).first)
          Dude::Dom::Jobs::Sort.new(@dom).call if move(homed(dude))
        end

        def checked(dudes)
          Dude::Dom::Store.new(@registry).open!(@dom)
          check.rename(dudes, @typed.first)
        end

        def ready(dudes)
          check.dudes(dudes)
          takeover
          dudes
        end

        def takeover
          return if Dude::Dudes::Aside.plan(@registry, @words).empty?

          Dude::Dudes::Aside.takeover(@registry, @words)
          reload
        end

        def reload = @registry = Dude::Transcript::DudeRegistry.new.tap(&:load)

        def check = MoveCheck.new(@registry, @dom, @words)

        def homed(dude)
          reload
          Dude::Dudes::Moves::Relocate::Move.new(dude.name, @dom, @registry).call
          dude
        end

        def renamed(dude)
          Dude::Dudes::Moves::MvNames.rename([dude], @typed.first, @registry)
          Dude::Dudes::Moves::Unfork.new(
            dude.name, @typed.first, @dom, @registry
          ).call
          MoveTarget.new(@typed.first, dude.id, dude.dom)
        end

        def move_all
          Dude::Dom::Store.new(@registry).open!(@dom)
          moved = ready(Targets.new(@words, @registry, takeover: false).call)
            .select { |dude| move(dude) }
          Dude::Dom::Jobs::Sort.new(@dom).call if moved.any?
        end

        def dom?
          @typed.first == 'dom' || Dude::Dom::Store.new(@registry).known?(@dom)
        end

        def rename
          return usage unless Dude::Grammar::Name.good?(@dom)

          dudes = Targets.new(@words, @registry, takeover: false).call
          check.rename(dudes, @dom)
          takeover
          Dude::Dudes::Moves::MvNames.rename(dudes, @dom, @registry)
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

        def transfer(dude)
          moved << dude.name
          Dude::Dom::Jobs::Move.new(@dom, dude.name).call
          set_row(dude.name)
          Dude::Dudes::Moves::Relocate::Dom.move(dude, @dom)
          puts "moved #{dude.name}: #{label(dude.dom)} → #{label(@dom)}"
        end

        def moved = @moved ||= []

        def forks(dude) = check.forks(dude)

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
end
