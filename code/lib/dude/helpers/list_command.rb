require_relative '../sentence'
require_relative '../loops/list'
require_relative '../loops/remove'
require_relative '../nags/list'
require_relative '../nags/remove'
require_relative 'selection'

module Dude
  module Helpers
    class ListCommand
      def initialize(words, registry)
        @words = words
        @registry = registry
        @sources = Selection.default_sources
        @terms = Dude::Sentence.new(words).terms
        @kind = list_kind
      end

      def listed?
        !@kind.nil?
      end

      def list
        puts source.call(narrowed)
      end

      def off
        found = narrowed
        clear(found, (1..found.size).to_a)
      end

      def rm(numbers)
        clear(narrowed, numbers)
      end

      private

      def list_kind
        term = @terms.reverse.find do |found|
          !found.minus? && @sources.key?(found.kind)
        end
        term&.kind
      end

      def source = @sources.fetch(@kind)

      def narrowed
        rows = @terms.one? ? source.rows : picked
        rows.reject { |row| @registry.removed.include?(row.first) }
      end

      def picked
        names = set_names
        source.rows.select { |row| names.include?(row.first) }
      end

      def set_names
        Selection.new(@words, @registry, @sources).blocks
          .flat_map { |_header, pairs| pairs.map(&:first) }
      end

      def clear(found, numbers)
        return remove_loops(found, numbers) if @kind == 'loops'

        Dude::Nags::Remove.new(found).call(numbers).each { |line| puts line }
      rescue Dude::Nags::Remove::Error, Dude::Loops::Remove::Error => e
        warn e.message
        exit 1
      end

      def remove_loops(found, numbers)
        results = Dude::Loops::Remove.new(found).call(numbers)
        exit 1 if results.include?(false)
      end
    end
  end
end
