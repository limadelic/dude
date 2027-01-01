require_relative '../../../terminal'
require_relative '../../../dudes/roster'
require_relative '../../../dudes/no_dude'
require_relative '../../../local/caller_local'
require_relative '../../../refusal'
require_relative '../usage'
require_relative '../../grammar/sentence'
require_relative '../../filters'
require_relative 'migos_each'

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
          DOM = 'dom'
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
            names = migos
            return Terminal.puts(empty) if names.empty?

            MigosEach.new(names, @words, @registry).call
          end

          def show
            names = migos
            return Terminal.puts(empty) if names.empty?

            names.each { |name| Terminal.puts name }
          end

          def set(words)
            names = words.map { |word| answer(word) }.uniq
            refuse_own if names.include?(owner)
            @roster.migos(owner, names)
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
            raise Refusal, MANY if @sentence.terms.any? { _1.kind == DOM }

            found = @sentence.terms.select { _1.kind == NAMED }
            raise Refusal, MANY if found.size > 1

            found.first&.name
          end

          def empty = "no migos, type: dude #{prefix}migos set NAME NAME"

          def prefix = named ? "#{named} " : ''
        end
      end
    end
  end
end
