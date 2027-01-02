require_relative '../../../terminal'
require_relative '../../../dudes/roster'
require_relative '../../../dudes/no_dude'
require_relative '../../../local/caller_local'
require_relative '../../../refusal'
require_relative '../usage'
require_relative '../../grammar/sentence'
require_relative '../../filters'
require_relative 'migos_each'
require_relative '../notes/plan_command'

module Dude
  module Interface
    module Commands
      module Acts
        class MigosCommand
          Roster = Dudes::Roster
          NoDude = Dudes::NoDude
          Caller = Local::CallerLocal
          include Usage
          Grammar = Interface::Grammar
          Sentence = Grammar::Sentence
          Filters = Interface::Filters
          NAMED = Filters::NAMED
          PlanCommand = Notes::PlanCommand
          SHAPES = [[:text], []]

          def self.shapes = SHAPES

          def initialize(words, registry, roster = Roster.new)
            @sentence = Sentence.new(words)
            @words = @sentence.words
            @registry = registry
            @roster = roster
          end

          def call
            return show if @words.empty?
            return set(@words.drop(1)) if @words.first == 'set'

            each
          end

          private

          def each
            return usage if lone?

            with_names do |names|
              next plan(names) if @words.first == 'plan'

              MigosEach.new(names, @words, @registry).call
            end
          end

          def lone? = @words.first == 'plan' && @words.size != 2

          def plan(names)
            words = names.flat_map { [NAMED, _1] } + @words
            PlanCommand.new(words, @registry).call
          end

          def show = with_names { |names| names.each { Terminal.puts _1 } }

          def with_names
            check_owner if named
            names = migos
            return Terminal.puts(empty) if names.empty?

            yield names
          end

          def set(words)
            check_owner
            names = words.map { |word| answer(word) }.uniq
            refuse_own if names.include?(owner)
            @roster.migos(owner, names)
          end

          def check_owner
            return if @registry.roster.key?(owner)

            raise NoDude.named(owner, @registry)
          end

          def refuse_own = raise(Refusal, "#{owner} cannot be its own migo")

          def answer(word)
            found = @registry.parentage.answering(word)
            raise NoDude.named(word, @registry) if found.empty?
            raise Refusal, MANY if found.size > 1

            found.first
          end

          def migos = @registry.roster.dig(owner, 'migos') || []

          def owner = @owner ||= named || Caller.new(@registry).name || 'dude'

          def named
            return if @sentence.terms.empty?
            return @sentence.terms.first.name if single_named?

            raise Refusal, MANY
          end

          def single_named?
            terms = @sentence.terms
            terms.one? && terms.first.kind == NAMED && !terms.first.minus?
          end

          def empty = "no migos, type: dude #{prefix}migos set NAME NAME"

          def prefix = named ? "#{named} " : ''
        end
      end
    end
  end
end
