require_relative '../../terminal'
require_relative '../../loops/agents'
require_relative '../../grammar/sentence'
require_relative '../../dudes/talk/gate'
require_relative '../../dudes/talk/message'
require_relative '../power/attempt'
require_relative '../target/targets'
require_relative '../usage'

module Dude
  module Helpers
    def self.message(...) = Acts.message(...)

    module Acts
      def self.message = MessageCommand

      class MessageCommand
        include Usage

        SHAPES = []

        def self.sent(name, text, kind)
          "“#{text}” → #{kind == :held ? 'held by' : 'sent to'} #{name}"
        end

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Dude::Grammar::Sentence.new(words)
          @text = @sentence.words.join(' ')
        end

        def call
          return usage if @sentence.terms.empty?
          return needs_one(@sentence.terms) if too_wide?

          deliver_to Target::Targets.new(@words, @registry).call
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
          return off(dude) unless live.include?(dude.name)

          reason = refusal(dude)
          return refused(reason) if reason

          send_to(dude.name)
        end

        def off(dude) = Terminal.puts("#{dude.name} is off")

        def send_to(name)
          kind = nil
          sent = Power::Attempt.call(name) { kind = send_text(name) }
          Terminal.puts self.class.sent(name, @text, kind) if sent
          sent
        end

        def refusal(dude)
          Dude::Dudes::Talk::Gate.check(dude.name, @text, @registry)
        end

        def refused(reason)
          Terminal.puts reason
          false
        end

        def send_text(name)
          Dude::Dudes::Talk::Message.new(name, @text).call
        end

        def live
          @live ||= Dude::Loops::Agents.new.rows.map { |row| row['name'] }
        end
      end
    end
  end
end
