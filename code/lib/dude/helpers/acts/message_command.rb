require_relative '../../terminal'
require_relative '../../claude/agents'
require_relative '../../dudes/talk/loops/attach'
require_relative '../../interface/grammar/sentence'
require_relative '../../dudes/talk/gate'
require_relative '../../dudes/talk/message'
require_relative '../../dudes/talk/attempt'
require_relative '../../interface/target/targets'
require_relative '../usage'

module Dude
  module Helpers
    module Acts
      class MessageCommand
        Grammar = Interface::Grammar
        include Usage
        include Grammar
        include Dudes::Talk
        Agents = Claude::Agents
        Attach = Dudes::Talk::Loops::Attach
        include Attach
        Attempt = Dudes::Talk::Attempt
        Targets = Interface::Target::Targets

        def self.shapes = []

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Sentence.new(words)
          @text = @sentence.words.join(' ')
        end

        def call
          return usage if @sentence.terms.empty?
          return needs_one(@sentence.terms) if too_wide?

          deliver_to Targets.new(@words, @registry, leave_out: true).call
        end

        def deliver_to(dudes)
          return fail_run('0 dudes') if dudes.empty?

          results = dudes.map { |dude| deliver(dude) }
          Terminal.exit 1 if results.include?(false) || !results.include?(true)
        end

        def fail_run(line)
          Terminal.puts line
          Terminal.exit 1
        end

        private

        def too_wide?
          @sentence.terms.all? { |term| term.kind == 'ls' && !term.minus? }
        end

        def deliver(dude)
          row = live.find { |found| found['name'] == dude.name }
          return off(dude) unless row

          reason = Attach.prompt?(row) ? "#{dude.name} #{TEXT}" : refusal(dude)
          return refused(reason) if reason

          send_to(dude.name)
        end

        def off(dude) = Terminal.puts("#{dude.name} is off")

        def send_to(name)
          kind = nil
          sent = Attempt.call(name) { kind = send_text(name) }
          Terminal.puts Message.sent(name, @text, kind) if sent
          sent
        end

        def refusal(dude)
          Gate.check(dude.name, @text, @registry)
        end

        def refused(reason)
          Terminal.puts reason
          false
        end

        def send_text(name)
          Message.new(name, @text).call
        end

        def live
          @live ||= Agents.new.rows
        end
      end
    end
  end
end
