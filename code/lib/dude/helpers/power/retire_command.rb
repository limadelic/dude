require_relative '../../dom/retirement'
require_relative '../../grammar/sentence'
require_relative '../../dudes/aside'
require_relative '../../dudes/sleep/park'
require_relative '../../dudes/parentage'
require_relative '../../dudes/roster'
require_relative '../../dudes/birth/start_folder'
require_relative 'attempt'
require_relative 'relaunch'
require_relative '../selection'
require_relative '../targets'

module Dude
  module Helpers
    module Power
      class RetireCommand
        def initialize(words, registry)
          @words = words
          @registry = registry
        end

        def remove
          targets = removal_targets
          dom_row(@registry).remove if dom_name
          run(targets) { |name, id, _row| remove_dude(name, id) }
        end

        def restore
          Dude::Dudes::Aside.takeover(@registry, @words)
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

        def remove_dude(name, id)
          park(name, id)
          mark(name, id)
          puts "removed: #{name}"
        end

        def park(name, id)
          Dude::Dudes::Sleep::Park.new(name, id, dead: true).call
        rescue Dude::Dudes::Claude::Failed => e
          mark(name, id) unless e.is_a?(Dude::Dudes::Claude::Busy)
          raise
        end

        def mark(name, id)
          Dude::Dudes::Roster.new.remove('silos', name, id)
        end

        def unmark(name)
          Dude::Dudes::Roster.new.restore('silos', name)
        end

        def launch_targets(targets, registry)
          parentage = registry.parentage
          targets.map do |name, id, _row|
            dom = parentage.dom(name)
            [name, id, Dude::Dudes::Birth::StartFolder.of(name, dom, registry)]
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
          terms = Dude::Grammar::Sentence.new(@words).terms
          terms.first if terms.one? && !terms.first.minus?
        end

        def run(targets)
          results = targets.map do |name, id, row|
            Attempt.call(name) { yield name, id, row }
          end
          exit 1 if results.include?(false)
        end

        def removal_targets
          Targets.new(@words, @registry).call.map do |dude|
            [dude.name, dude.id, @registry.roster[dude.name]]
          end
        end

        def pending(registry, every: false)
          names = Selection.new(words_for(registry), registry)
            .dude_names(every: every)
          ordered(names.map { |name| [name, registry.roster[name]] })
            .map { |name, row| [name, row['id'], row] }
        end

        def words_for(registry)
          @words.map { |word| set_aside_name(word, registry) || word }
        end

        def set_aside_name(word, registry)
          return if registry.roster.key?(word)

          registry.roster.select { |_, row| row['was'] == word }.keys.last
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
end
