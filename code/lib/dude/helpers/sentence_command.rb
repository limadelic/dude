require_relative '../sentence'
require_relative '../dom/sort'
require_relative '../dom/store'
require_relative '../dom/unknown'
require_relative '../loops/list'
require_relative '../loops/remove'
require_relative '../nags/list'
require_relative '../nags/remove'
require_relative '../silo/eli_check'
require_relative '../silo/list'
require_relative '../silo/report'
require_relative 'selection'

module Dude
  module Helpers
    class SentenceCommand
      USAGE = 'Usage: dude FILTERS [COMMAND]'
      ACTIONS = {
        'list' => :list, 'off' => :off, 'rm' => :rm, 'sort' => :sort,
        'eli' => :eli
      }
      LISTS = { 'nags' => Dude::Nags::List, 'loops' => Dude::Loops::List }

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
      end

      def call
        send(ACTIONS.fetch(@sentence.command, :usage))
      rescue Dude::Dom::Unknown => e
        abort e.message
      end

      private

      def list
        return usage if color? || minus_only?
        return Selection.new(@words, @registry).call unless single

        alone
      end

      def alone
        return puts(LISTS.fetch(single).new.call) if LISTS.key?(single)
        return named if single.match?(/\A(silo|don) /)

        Selection.new(@words, @registry).call
      end

      def named
        word, name = single.split(' ', 2)
        word == 'silo' ? check(name) : dons(name)
      end

      def off
        return usage unless listed?

        found = rows
        clear(found, (1..found.size).to_a)
      end

      def rm
        return usage unless listed?

        clear(rows, @sentence.words.map(&:to_i))
      end

      def sort
        return usage unless single&.start_with?('dom ')

        Dude::Dom::Sort.new(single.delete_prefix('dom ')).call
      end

      def eli
        return usage if color?

        blocks = Selection.new(@words, @registry).blocks
        check = Dude::Silo::EliCheck.new(blocks)
        puts check.lines
        exit 1 if check.failed?
      end

      def check(name)
        report = Dude::Silo::Report.new(name)
        puts report.call
        exit 1 unless report.ok?
      end

      def dons(dom)
        Dude::Dom::Store.new(@registry).verify!(dom)
        puts Dude::Silo::List.new.dons(dom)
      end

      def clear(found, numbers)
        return Dude::Loops::Remove.new(found).call(numbers) unless listed_nags?

        Dude::Nags::Remove.new(found).call(numbers).each { |line| puts line }
      rescue Dude::Nags::Remove::Error, Dude::Loops::Remove::Error => e
        warn e.message
        exit 1
      end

      def rows
        LISTS.fetch(single).new.rows
      end

      def listed?
        LISTS.key?(single)
      end

      def listed_nags?
        single == 'nags'
      end

      def single
        @sentence.filters.first if @sentence.filters.one?
      end

      def color?
        @sentence.filters.any? { |text| text.delete_prefix('-') == 'color' }
      end

      def minus_only?
        @sentence.filters.all? { |text| text.start_with?('-') }
      end

      def usage
        warn USAGE
        exit 1
      end
    end
  end
end
