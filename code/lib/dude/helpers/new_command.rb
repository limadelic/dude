require_relative '../sentence'
require_relative '../dom/creation'
require_relative '../dom/fork_creation'
require_relative '../dom/store'
require_relative '../silo/creation'
require_relative '../silo/paint'
require_relative '../silo/parentage'
require_relative '../silo/roster'
require_relative 'selection'
require_relative 'targets'
require_relative 'usage'

module Dude
  module Helpers
    class NewCommand
      include Usage

      PLAIN = /\A\S+ \S+\z/
      FORK = /\A\S+ ⑂ \S+\z/
      SHAPES = [
        ['solo', :name], ['fork', :name], ['dom', :name, :name], ['dom', :name]
      ]
      TAIL = { 'solo' => ['color', Dude::Silo::Paint::COLOR] }

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
      end

      def call
        return new_dom if new_dom?
        return new_forks if fork_of_set?
        return usage unless solo_of_dom?

        store.verify!(dom_name)
        Dude::Silo::Creation.new(name, dom, @registry, color).call
      end

      private

      def new_dom?
        @sentence.words.first == 'dom' && @sentence.terms.empty?
      end

      def new_dom
        return fork_dom if FORK.match?(name)
        return usage unless PLAIN.match?(name)

        Dude::Dom::Creation.new(*name.split(' '), @registry).call
      end

      def fork_dom
        store.verify!(Dude::Dom::Store.parent(name))
        Dude::Dom::ForkCreation.new(name, @registry).call
      end

      def fork_of_set?
        @sentence.words.first == 'fork' && @sentence.terms.any?
      end

      def new_forks
        Selection.new(@words, @registry).call
        failed = targets.reject { |silo| fork(silo) }
        exit 1 if failed.any?
      end

      def targets = Targets.new(@words, @registry).call

      def parentage = @parentage ||= Dude::Silo::Parentage.new(@registry.roster)

      def fork(silo)
        return refuse(silo) if parentage.fork?(silo.name)

        name = "#{silo.name} ⑂ #{suffix}"
        Dude::Silo::Roster.new.add('silos', name, row(silo, name))
        puts "made: #{name}"
        true
      end

      def refuse(silo)
        puts "failed: #{silo.name} is a fork"
        false
      end

      def row(silo, name)
        {
          'id' => name, 'dom' => silo.dom,
          'parent' => silo.name, 'fork' => suffix
        }
      end

      def suffix = @sentence.words.drop(1).join(' ')

      def solo_of_dom?
        @sentence.words.first == 'solo' && plain_dom?
      end

      def plain_dom?
        terms = @sentence.terms
        terms.one? && terms.first.kind == 'dom' && !terms.first.minus?
      end

      def name = solo_words.join(' ')

      def solo_words
        colored? ? @sentence.words[1..-3] : @sentence.words.drop(1)
      end

      def color = colored? ? @sentence.words.last : nil

      def colored? = @sentence.words[-2] == 'color'

      def dom_name = @sentence.terms.first.name

      def dom = store.load.find { |entry| entry['name'] == dom_name }

      def store = Dude::Dom::Store.new(@registry)
    end
  end
end
