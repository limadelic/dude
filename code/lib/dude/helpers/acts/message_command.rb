require_relative '../../terminal'
require_relative '../../claude/agents'
require_relative '../../loops/attach'
require_relative '../../grammar/sentence'
require_relative '../../dudes/talk/gate'
require_relative '../../dudes/talk/message'
require_relative '../power/attempt'
require_relative '../target/targets'
require_relative '../usage'

module Dude
  module Helpers
    module Acts
      class MessageCommand
        include Usage
        include Grammar
        include Dudes::Talk
        Agents = Claude::Agents
        Attach = Loops::Attach
        include Attach
        Attempt = Power::Attempt
        Targets = Helpers::Target::Targets

        def self.shapes = []

        def self.sent(name, text, kind)
          "“#{text}” → #{kind == :held ? 'held by' : 'sent to'} #{name}"
        end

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
          Terminal.puts self.class.sent(name, @text, kind) if sent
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
