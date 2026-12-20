require_relative '../loops/agents'
require_relative '../sentence'
require_relative '../silo/message'
require_relative 'attempt'
require_relative 'targets'

module Dude
  module Helpers
    class MessageCommand
      SHAPES = []

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
        @text = @sentence.words.join(' ')
      end

      def call
        return too_wide if too_wide?

        silos = Targets.new(@words, @registry).call
        puts "#{filter}: #{@text}"
        results = silos.map { |silo| deliver(silo) }
        exit 1 if results.include?(false)
      end

      private

      def too_wide?
        @sentence.terms.all? { |term| term.kind == 'silos' && !term.minus? }
      end

      def too_wide
        puts 'failed: set too wide'
        exit 1
      end

      def filter = @words.first(@words.size - @sentence.words.size).join(' ')

      def deliver(silo)
        return puts("#{silo.name} is off") unless live.include?(silo.name)

        sent = Attempt.call(silo.name) { send_text(silo.name) }
        puts "sent to #{silo.name}" if sent
        sent
      end

      def send_text(name)
        Dude::Silo::Message.new(name, @text).call
      end

      def live
        @live ||= Dude::Loops::Agents.new.rows.map { |row| row['name'] }
      end
    end
  end
end
