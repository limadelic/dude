require 'json'
require_relative '../../env'
require_relative '../../files'
require_relative '../../local/field'
require_relative '../../minion/desk'
require_relative '../../transcript/dude_registry'
require_relative '../parentage'

module Dude
  module Dudes
    def self.gate(...) = Talk.gate(...)
    def self.gate_class = Talk.gate_class

    module Talk
      def self.gate(...) = Gate.new(...)
      def self.gate_class = Gate

      class Gate
        DudeRegistry = Transcript::DudeRegistry
        Field = Local::Field

        Broken = Files::Broken

        FILE = 'CLAUDE.md'
        LABEL = '^[ \t]*(?:(?:[-*]|\d+\.)[ \t]+)?' \
                '\*{0,2}%s(?:\*{0,2}:|:\*{0,2})'

        def self.check(receiver, text, registry)
          sender = Minion.desk(nil).name(Env.session)
          new(sender, receiver, text, registry).reason
        rescue Broken
          nil
        end

        def initialize(sender, receiver, text,
          registry = DudeRegistry.new)
          @sender = sender
          @receiver = receiver
          @text = text
          @registry = registry
        end

        def reason
          @registry.load
          return unless @sender && home_of(@receiver)

          from_reason || rule_two
        end

        private

        def from_reason
          from = to_field('from')
          return unless from && !peer?(from)

          "only #{from} talks to #{role(@receiver)}, send it to #{from}"
        end

        def rule_two
          return if @text.nil? || answer? || re?
          return unless missing?

          "#{role(@receiver)} only does #{to_field('does')}, with #{labels}"
        end

        def peer?(from)
          role(@sender) == from && same_dom?
        end

        def answer?
          field(home_of(@sender), 'from') == role(@receiver) && same_dom?
        end

        def same_dom? = dom(@sender) == dom(@receiver)

        def re? = @text.to_s.match?(/\Are:/i)

        def missing?
          needs.any? { |word| !label?(word) }
        end

        def needs = to_field('needs').to_s.split(',').map(&:strip)

        def labels
          head = needs[0...-1].map { "#{_1}:" }.join(', ')
          [head, "#{needs.last}:"].reject(&:empty?).join(' and ')
        end

        def label?(word)
          Regexp.new(format(LABEL, Regexp.escape(word)), 'i').match?(@text)
        end

        def role(name) = base(name).split('.').last

        def base(name) = name.split(Parentage.mark, 2).first

        def home_of(name) = roster.dig(base(name), 'home')

        def dom(name) = Parentage.new(roster).dom(name)

        def roster = @registry.roster

        def to_field(key) = field(home_of(@receiver), key)

        def field(home, key)
          Field.new(home && File.join(home, FILE), key).text
        end
      end
    end
  end
end
