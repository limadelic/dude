require_relative '../loops/agents'
require_relative '../sentence'
require_relative '../dudes/message'
require_relative 'attempt'
require_relative 'targets'
require_relative 'usage'

module Dude
  module Helpers
    class MessageCommand
      include Usage

      SHAPES = []

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
        @text = @sentence.words.join(' ')
      end

      def call
        return usage if @sentence.terms.empty?
        return too_wide if too_wide?

        deliver_to Targets.new(@words, @registry).call
      end

      def deliver_to(dudes)
        puts "#{filter}: #{@text}"
        results = dudes.map { |dude| deliver(dude) }
        exit 1 if results.include?(false)
      end

      private

      def too_wide?
        @sentence.terms.all? { |term| term.kind == 'ls' && !term.minus? }
      end

      def too_wide
        puts 'failed: set too wide'
        exit 1
      end

      def filter
        words = @words.first(@words.size - @sentence.words.size)
        (words - [Sentence::NAMED]).join(' ')
      end

      def deliver(dude)
        return puts("#{dude.name} is off") unless live.include?(dude.name)

        sent = Attempt.call(dude.name) { send_text(dude.name) }
        puts "sent to #{dude.name}" if sent
        sent
      end

      def send_text(name)
        Dude::Dudes::Message.new(name, @text).call
      end

      def live
        @live ||= Dude::Loops::Agents.new.rows.map { |row| row['name'] }
      end
    end
  end
end
