require_relative '../../env'
require_relative '../../terminal'
require_relative '../../grammar/sentence'
require_relative '../../dudes/sleep/park'
require_relative '../../dudes/birth/start_folder'
require_relative '../../dudes/talk/gate'
require_relative 'attempt'
require_relative 'relaunch'
require_relative 'restore_command'
require_relative '../selection'
require_relative '../target/targets'
require_relative '../usage'

module Dude
  module Helpers
    module Power
      class SwitchCommand
        include Usage
        include Grammar
        Park = Dudes::Sleep::Park
        StartFolder = Dudes::Birth::StartFolder
        Gate = Dudes::Talk::Gate
        Targets = Helpers::Target::Targets

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Sentence.new(words)
        end

        def off
          run { |dude| stop(dude) }
        end

        def on
          return RestoreCommand.new(@words, @registry).call if removed?

          results = launches(targets)
          results.each { |result| Terminal.puts line(result) }
          failed = results.any? { |_name, status, _value| status == :failed }
          Terminal.exit 1 if failed
        end

        def targets(takeover: true)
          check
          return Targets.new(@words, @registry).call if takeover

          Targets.new(@words, @registry, takeover: false).call
        end

        private

        def removed? = Selection.new(@words, @registry).gone_named?

        def check
          needs_one(@sentence.terms)
          empty = @sentence.terms.empty?
          needs_name('off') if empty && @sentence.command == 'off'
        end

        def run
          results = targets.map do |dude|
            Attempt.call(dude.name) { yield dude }
          end
          Terminal.exit 1 if results.include?(false)
        end

        def self.already(name) = "#{name} is off already"

        def stop(dude)
          unless running?(dude)
            return Terminal.puts(SwitchCommand.already(dude.name))
          end

          park(dude)
          Terminal.puts "off: #{dude.name}" unless caller?(dude)
        end

        def running?(dude) = Park.new(
          dude.name,
          dude.id
        ).live?

        def park(dude)
          Park.new(dude.name, dude.id).call do
            announce(dude) if caller?(dude)
          end
        end

        def announce(dude)
          Terminal.puts "off: #{dude.name}"
          Terminal.flush
        end

        def launches(dudes)
          checks = dudes.map { |dude| [dude, refusal(dude)] }
          started = start(checks.reject(&:last).map(&:first))
          checks.map do |dude, reason|
            reason ? refused(dude, reason) : started.shift
          end
        end

        def start(dudes) = Relaunch.new(dudes.map { |dude| launch(dude) }).call

        def refusal(dude)
          Gate.check(dude.name, nil, @registry)
        end

        def refused(dude, reason) = [dude.name, :failed, reason]

        def launch(dude) = [dude.name, dude.id, folder(dude)]

        def line((name, status, value))
          return "#{name} is on already" if status == :on
          return "on: #{name}" if status == :launched

          value
        end

        def caller?(dude) = dude.id == Env.session

        def folder(dude)
          StartFolder.of(dude.name, dude.dom, @registry)
        end
      end
    end
  end
end
