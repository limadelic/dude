require_relative '../../../terminal'
require_relative '../../../refusal'
require_relative '../../grammar/sentence'
require_relative '../../../dudes/sleep/retire'
require_relative '../../../dudes/talk/attempt'
require_relative 'only_dom'
require_relative 'drop_struck'
require_relative '../../target/targets'

module Dude
  module Interface
    module Commands
      module Power
        class RetireCommand
          Grammar = Interface::Grammar
          Retire = Dudes::Sleep::Retire
          Targets = Interface::Target::Targets
          Sentence = Grammar::Sentence
          Attempt = Dudes::Talk::Attempt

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
            Retire.new(name, id).call
            Terminal.puts "removed: #{name}"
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
end
