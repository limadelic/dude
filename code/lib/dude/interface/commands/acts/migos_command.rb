require_relative '../../../terminal'
require_relative '../../../dudes/roster'
require_relative '../../../dudes/no_dude'
require_relative '../../../local/caller_local'
require_relative '../../../refusal'
require_relative '../usage'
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

          EMPTY = 'no migos, type: dude migos set NAME NAME'

          def initialize(words, registry, roster = Roster.new)
            @words = words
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
            return Terminal.puts(EMPTY) if names.empty?

            MigosEach.new(names, @words, @registry).call
          end

          def show
            names = migos
            return Terminal.puts(EMPTY) if names.empty?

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

          def owner = @owner ||= Caller.new(@registry).name || 'dude'
        end
      end
    end
  end
end
