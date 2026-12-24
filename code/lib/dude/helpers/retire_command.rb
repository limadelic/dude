require_relative '../dom/retirement'
require_relative '../sentence'
require_relative '../silo/park'
require_relative '../silo/roster'
require_relative '../silo/start_folder'
require_relative 'attempt'
require_relative 'relaunch'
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
        run(targets) { |name, id, _row| remove_silo(name, id) }
      end

      def restore
        retired = @registry.retired
        targets = pending(retired, every: true)
        unmark_all(targets, retired)
        report(Relaunch.new(launch_targets(targets, retired)).call)
      end

      private

      def unmark_all(targets, retired)
        dom_row(retired).restore if dom_name
        targets.each { |name, _id, _row| unmark(name) }
      end

      def remove_silo(name, id)
        park(name, id)
        mark(name)
        puts "removed: #{name}"
      end

      def park(name, id)
        Dude::Silo::Park.new(name, id).call
      rescue Dude::Silo::Claude::Failed => e
        mark(name) unless e.is_a?(Dude::Silo::Claude::Busy)
        raise
      end

      def mark(name)
        Dude::Silo::Roster.new.remove('silos', name)
      end

      def unmark(name)
        Dude::Silo::Roster.new.restore('silos', name)
      end

      def launch_targets(targets, registry)
        targets.map do |name, id, row|
          [name, id, Dude::Silo::StartFolder.of(name, row['dom'], registry)]
        end
      end

      def report(results)
        results.each { |result| puts back_line(result) }
        exit 1 if results.any? { |_name, status, _value| status == :failed }
      end

      def back_line((name, status, value))
        return "failed: #{value}" if status == :failed

        "back: #{name}"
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
          Attempt.call(name) { yield name, id, row }
        end
        exit 1 if results.include?(false)
      end

      def pending(registry, every: false)
        names = Selection.new(@words, registry).silo_names(every: every)
        ordered(names.map { |name| [name, registry.roster[name]] })
          .map { |name, row| [name, row['id'], row] }
      end

      def ordered(pairs)
        mine, others = pairs.partition do |_name, row|
          row['id'] == ENV['CLAUDE_CODE_SESSION_ID']
        end
        others + mine
      end
    end
  end
end
