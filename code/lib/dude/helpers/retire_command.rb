require_relative '../dom/retirement'
require_relative '../sentence'
require_relative '../silo/claude'
require_relative '../silo/roster'
require_relative '../silo/stop'
require_relative '../silo/wake'
require_relative 'selection'

module Dude
  module Helpers
    class RetireCommand
      def initialize(words, registry)
        @words = words
        @registry = registry
      end

      def remove
        targets = pending(@registry)
        dom_row(@registry).remove if dom_name
        run(targets) { |name, id| remove_silo(name, id) }
      end

      def restore
        retired = @registry.retired
        targets = pending(retired)
        dom_row(retired).restore if dom_name
        run(targets) { |name, id, row| restore_silo(name, id, retired, row) }
      end

      private

      def remove_silo(name, id)
        Dude::Silo::Roster.new.remove('silos', name)
        Dude::Silo::Stop.new(id).call
        puts "removed: #{name}"
      end

      def restore_silo(name, id, registry, row)
        Dude::Silo::Roster.new.restore('silos', name)
        Dude::Silo::Wake.new(id, folder(registry, row)).call
        puts "back: #{name}"
      end

      def dom_row(registry)
        Dude::Dom::Retirement.new(dom_name, registry)
      end

      def dom_name
        term = single_term
        term.name if term&.kind == 'dom'
      end

      def single_term
        terms = Dude::Sentence.new(@words).terms
        terms.first if terms.one? && !terms.first.minus?
      end

      def run(targets)
        results = targets.map do |name, id, row|
          attempt { yield name, id, row }
        end
        exit 1 if results.include?(false)
      end

      def attempt
        yield
        true
      rescue Dude::Silo::Claude::Failed => e
        puts "failed: #{e.message}"
        false
      end

      def pending(registry)
        names = Selection.new(@words, registry).silo_names
        ordered(names.map { |name| [name, registry.roster[name]] })
          .map { |name, row| [name, row['id'], row] }
      end

      def ordered(pairs)
        mine, others = pairs.partition do |_name, row|
          row['id'] == ENV['CLAUDE_CODE_SESSION_ID']
        end
        others + mine
      end

      def folder(registry, row)
        File.expand_path(registry.doms.dig(row['dom'], 'path'))
      end
    end
  end
end
