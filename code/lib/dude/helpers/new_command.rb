require_relative '../default_name'
require_relative '../name'
require_relative '../sentence'
require_relative '../dom/creation'
require_relative '../dom/fork_creation'
require_relative '../dom/store'
require_relative '../dudes/creation'
require_relative '../dudes/named'
require_relative '../dudes/paint'
require_relative '../dudes/parentage'
require_relative '../dudes/roster'
require_relative 'caller_local'
require_relative 'selection'
require_relative 'targets'
require_relative 'usage'

module Dude
  module Helpers
    class NewCommand
      include Usage

      PLAIN = /\A\S+ \S+\z/
      FORK = /\A\S+ ⑂ \S+\z/
      NAME = Dude::Name::SINGLE
      COLORED = ['color', Dude::Dudes::Paint::COLOR]
      SHAPES = [
        ['solo', :name], ['fork', :name], ['dom', :name, :name], ['dom', :name],
        [NAME], COLORED, []
      ]
      TAIL = Hash.new do |_, head|
        COLORED if head == 'solo' || NAME.match?(head)
      end

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
      end

      def call
        return new_dom if new_dom?
        return new_forks if fork_of_set?
        return usage unless solo? || default? || free?

        dude.call
      end

      def dude = dom_name ? solo_dude : free_dude

      private

      def new_dom?
        @sentence.words.first == 'dom' && @sentence.terms.empty?
      end

      def new_dom
        return fork_dom if FORK.match?(dom_words)
        return usage unless PLAIN.match?(dom_words)

        Dude::Dom::Creation.new(*dom_words.split(' '), @registry).call
      end

      def fork_dom
        store.open!(Dude::Dom::Store.parent(dom_words))
        Dude::Dom::ForkCreation.new(dom_words, @registry).call
      end

      def dom_words = @sentence.words.drop(1).join(' ')

      def fork_of_set?
        @sentence.words.first == 'fork' && @sentence.terms.any?
      end

      def new_forks
        Dude::Dudes::Named.new(@sentence.terms, @registry).refuse
        Selection.new(@words, @registry).call
        failed = targets.reject { |dude| fork(dude) }
        exit 1 if failed.any?
      end

      def targets = Targets.new(@words, @registry).call

      def parentage
        @parentage ||= Dude::Dudes::Parentage.new(@registry.roster)
      end

      def fork(dude)
        return refuse(dude) if parentage.fork?(dude.name)

        name = "#{dude.name} ⑂ #{suffix}"
        Dude::Dudes::Roster.new.add('silos', name, row(dude, name))
        puts "made: #{name}"
        true
      end

      def refuse(dude)
        warn "failed: #{dude.name} is a fork"
        false
      end

      def row(dude, name)
        { 'dom' => dude.dom, 'parent' => dude.name, 'fork' => suffix }.compact
      end

      def suffix = @sentence.words.drop(1).join(' ')

      def default? = Dude::DefaultName.new_default?(@sentence)

      def free? = bare_name? && dom_name.nil?

      def free_dude = Dudes::Creation.new(name, nil, @registry, color)

      def solo_dude
        store.open!(dom_name)
        Dude::Dudes::Creation.new(name, dom, @registry, color)
      end

      def solo?
        return plain_dom? if @sentence.words.first == 'solo'

        bare_name? && dom_name
      end

      def bare_name?
        NAME.match?(@sentence.words.first.to_s) &&
          (@sentence.terms.empty? || plain_dom?)
      end

      def plain_dom?
        terms = @sentence.terms
        terms.one? && terms.first.kind == 'dom' && !terms.first.minus?
      end

      def name = default? ? nil : solo_words.join(' ')

      def solo_words
        words = @sentence.words
        words = words.drop(1) if words.first == 'solo'
        colored? ? words[0..-3] : words
      end

      def color = colored? ? @sentence.words.last : nil

      def colored? = @sentence.words[-2] == 'color'

      def dom_name
        @sentence.terms.first&.name || CallerLocal.new(@registry).dom
      end

      def dom = store.load.find { |entry| entry['name'] == dom_name }

      def store = Dude::Dom::Store.new(@registry)
    end
  end
end
