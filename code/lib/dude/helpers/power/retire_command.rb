require_relative '../../claude/failure/busy'
require_relative '../../terminal'
require_relative '../../refusal'
require_relative '../../grammar/sentence'
require_relative '../../dudes/sleep/park'
require_relative '../../dudes/roster'
require_relative 'attempt'
require_relative 'only_dom'
require_relative 'drop_struck'
require_relative '../target/targets'

module Dude
  module Helpers
    module Power
      class RetireCommand
        Park = Dudes::Sleep::Park
        Failed = Claude::Failure::Failed
        Busy = Claude::Failure::Busy
        Roster = Dudes::Roster
        Targets = Helpers::Target::Targets
        Sentence = Grammar::Sentence

        def initialize(words, registry)
          @words = words
          @registry = registry
        end

        def remove
          refuse_every

          struck = DropStruck.new(@words, @registry).call
          return print_struck(struck) if struck

          run_targets
        end

        private

        def refuse_every
          return unless Sentence.every?(@words)

          raise Refusal, 'rm takes one dude at a time: name one'
        end

        def run_targets
          targets = Targets.new(@words, @registry).call
          OnlyDom.new(@words).row(@registry)&.remove
          run(targets) { |dude| remove_dude(dude.name, dude.id) }
        end

        def print_struck(names)
          names.each { |name| Terminal.puts "removed: #{name}" }
        end

        def remove_dude(name, id)
          park(name, id)
          mark(name, id)
          Terminal.puts "removed: #{name}"
        end

        def park(name, id)
          Park.new(name, id, dead: true).call
        rescue Failed => e
          mark(name, id) unless e.is_a?(Busy)
          raise
        end

        def mark(name, id)
          Roster.new.remove('dudes', name, id)
        end

        def run(targets)
          results = targets.map do |dude|
            Attempt.call(dude.name) { yield dude }
          end
          Terminal.exit 1 if results.include?(false)
        end
      end
    end
  end
end
