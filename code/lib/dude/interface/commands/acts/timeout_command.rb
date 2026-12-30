require_relative '../../../terminal'
require_relative '../../../dudes/dom/store'
require_relative '../../filters'
require_relative '../../grammar/sentence'
require_relative '../../grammar/value_group'
require_relative '../../../minion/saved'
require_relative '../../../dudes/no_dude'
require_relative '../usage'

module Dude
  module Interface
    module Commands
      module Acts
        class TimeoutCommand
          Grammar = Interface::Grammar
          NoDude = Dudes::NoDude
          include Usage
          NAMED = Filters::NAMED
          Saved = Minion::Saved
          Store = Dudes::Dom::Store
          Sentence = Grammar::Sentence
          PATTERNS = Grammar::ValueGroup::PATTERNS

          SHAPES = [[PATTERNS['timeout']], []]
          KINDS = { NAMED => :dude, 'dom' => :dom }

          def self.shapes = SHAPES

          def initialize(words, registry, saved = Saved.new)
            @sentence = Sentence.new(words)
            @registry = registry
            @saved = saved
          end

          def call
            kind, name = target
            return usage unless kind

            verify(kind, name)
            Terminal.puts line(timeout_now(kind, name), kind, name)
          end

          private

          def target
            terms = @sentence.terms
            return [:default, nil] if terms.empty?

            kind = KINDS[terms.first.kind] if terms.size == 1
            [kind, terms.first.name]
          end

          def minutes = @sentence.words.first&.to_i

          def verify(kind, name)
            case kind
            when :dude then check_dude(name)
            when :dom then Store.new(@registry).verify!(name)
            end
          end

          def check_dude(name)
            raise NoDude, "no dude named #{name}" unless dude?(name)
          end

          def dude?(name)
            @registry.load
            @registry.known.include?(name)
          end

          def off? = @sentence.words.first == 'off'

          def timeout_now(kind, name)
            return @saved.limits unless off? || minutes

            @saved.save(change(@saved.limits, kind, name))
            @saved.limits
          end

          def change(limits, kind, name)
            return limits.without(kind, name) if off?

            limits.with(kind, name, minutes)
          end

          def line(limits, kind, name)
            time, source = limits.of(*place(kind, name))
            "#{time} #{source}"
          end

          def place(kind, name)
            case kind
            when :dude then [name, @registry.parentage.dom(name)]
            when :dom then [nil, name]
            else [nil, nil]
            end
          end
        end
      end
    end
  end
end
