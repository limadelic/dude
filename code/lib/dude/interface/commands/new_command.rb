require_relative '../../terminal'
require_relative '../grammar/names/default_name'
require_relative '../grammar/name'
require_relative '../grammar/sentence'
require_relative '../../dudes/dom/creation'
require_relative '../../dudes/dom/fork_creation'
require_relative '../../dudes/dom/store'
require_relative '../../dudes/birth/creation'
require_relative '../target/named'
require_relative '../../dudes/paint'
require_relative '../../helpers/caller_local'
require_relative '../../dudes/birth/forks/new_forks'
require_relative '../grammar/entry/own_fork'
require_relative '../target/selection'
require_relative '../target/targets'
require_relative 'usage'

module Dude
  module Interface
    module Commands
      class NewCommand
        include Usage
        include Dudes::Dom
        include Interface::Grammar
        include Names
        Selection = Interface::Target::Selection
        Targets = Interface::Target::Targets
        NewForks = Dudes::Birth::Forks::NewForks
        OwnFork = Entry::OwnFork
        Creation = Dudes::Birth::Creation
        DomCreation = Dudes::Dom::Creation
        Named = Interface::Target::Named
        CallerLocal = Helpers::CallerLocal
        SINGLE = Name::SINGLE
        COLOR = Dudes::Paint::COLOR

        PLAIN = /\A\S+ \S+\z/
        FORK = /\A\S+ ⑂ \S+\z/
        SHAPES = [
          ['solo', :name], ['fork', :name], ['dom', :name, :name],
          ['dom', :name], [SINGLE], ['color', COLOR], []
        ]
        TAIL = Hash.new do |_, head|
          ['color', COLOR] if head == 'solo' || SINGLE.match?(head)
        end

        def self.shapes = SHAPES
        def self.tail = TAIL

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Sentence.new(words)
        end

        def call
          return new_dom if new_dom?
          return new_forks(@words) if fork_set?
          return new_forks(own_fork.words) if own_fork?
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

          DomCreation.new(*dom_words.split(' '), @registry).call
        end

        def fork_dom
          store.open!(Branch.parent(dom_words))
          ForkCreation.new(dom_words, @registry).call
        end

        def dom_words = @sentence.words.drop(1).join(' ')

        def fork_set?
          @sentence.words.first == 'fork' && @sentence.terms.any?
        end

        def new_forks(words)
          Named.new(Sentence.new(words).terms, @registry).refuse
          Selection.new(words, @registry).call
          failed = NewForks.new(targets(words), suffix, @registry).call
          Terminal.exit 1 if failed.any?
        end

        def targets(words) = Targets.new(words, @registry).call

        def own_fork?
          @sentence.words.first == 'fork' && @sentence.terms.empty? &&
            !suffix.empty?
        end

        def own_fork = OwnFork.new(@words, suffix, @registry)

        def suffix = @sentence.words.drop(1).join(' ')

        def default? = DefaultName.new_default?(@sentence)

        def free? = bare_name? && dom_name.nil?

        def free_dude = Creation.new(name, nil, @registry, color)

        def solo_dude
          store.open!(dom_name)
          Creation.new(name, dom, @registry, color)
        end

        def solo?
          return plain_dom? if @sentence.words.first == 'solo'

          bare_name? && dom_name
        end

        def bare_name?
          SINGLE.match?(@sentence.words.first.to_s) &&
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

        def store = Store.new(@registry)
      end
    end
  end
end
