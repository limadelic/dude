require_relative '../../grammar/sentence'
require_relative '../views/list_command'
require_relative '../../target/selection'
require_relative '../../../dudes/lists/numbered'
require_relative '../../../dudes/roster/off'
require_relative '../../../dudes/roster/struck'
require_relative 'retire_command'
require_relative '../usage'

module Dude
  module Interface
    module Commands
      module Power
        class RmCommand
          Grammar = Interface::Grammar
          Filters = Interface::Filters
          NAMED = Filters::NAMED
          include Interface::Commands::Usage
          include Grammar
          ListCommand = Views::ListCommand
          Selection = Interface::Target::Selection
          Numbered = Dudes::Lists::Numbered
          Off = Dudes::Roster::Off
          Struck = Dudes::Roster::Struck
          Retire = RetireCommand

          def self.shapes = [[:numbers]]
          NUMBER = ->(word) { Integer(word, exception: false) || word }

          def initialize(words, registry, off: Off.new)
            @words = words
            @registry = registry
            @off = off
            @sentence = Sentence.new(words)
            @lists = ListCommand.new(words, registry)
          end

          def call
            return by_number if by_number?

            needs_one(@sentence.terms)
            act
          end

          private

          def act
            return RetireCommand.new(@words, @registry).remove if retiring?
            return needs_name('rm') if @sentence.terms.empty?
            return usage unless @lists.listed?
            return @lists.off if @sentence.words.empty?

            @lists.rm(@sentence.words.map(&NUMBER))
          end

          def retiring?
            !@lists.listed? && @sentence.words.empty? && @sentence.terms.any?
          end

          def by_number?
            return false unless @words.take(2) == %w[ls rm]

            numbers = @words.drop(2)
            numbers.any? && numbers.all? { |word| word.match?(/\A\d+\z/) }
          end

          def by_number
            rows = Numbered.new(Selection.new(@words, @registry).blocks).rows
            picked = @sentence.words.map(&NUMBER).uniq
            found = picked.map { |number| row_of(number, rows) }
            found.each { |name, id| take(name, id) }
          end

          def row_of(number, rows)
            row = rows[number - 1] if number.is_a?(Integer) && number.positive?
            return row if row

            Terminal.warn "no dude #{number}"
            Terminal.exit 1
          end

          def take(name, id)
            return drop(name) if id.nil? && struck?(name)
            return retire(name) unless id

            @off.hide(id, name)
            Terminal.puts "off the list: #{name}"
          end

          def struck?(name) = @registry.removed.include?(name)

          def drop(name)
            Struck.new(@registry).drop(name)
            Terminal.puts "removed: #{name}"
          end

          def retire(name)
            words = [NAMED, *name.split(' '), 'rm']
            Retire.new(words, @registry).remove
          end
        end
      end
    end
  end
end
