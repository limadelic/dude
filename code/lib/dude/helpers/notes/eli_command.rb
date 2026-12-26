require_relative '../../grammar/sentence'
require_relative '../../eli'
require_relative '../../local/block'
require_relative '../../local/resolver'
require_relative '../../local/session'
require_relative '../../dudes/checks/eli_argv'
require_relative '../../dudes/checks/eli_check'
require_relative 'eli_native'
require_relative '../selection'
require_relative '../usage'

module Dude
  module Helpers
    module Notes
      class EliCommand
        include Usage

        SHAPES = [['global'], ['pr'], ['local'], []]

        def initialize(words, registry)
          @words = words
          @registry = registry
        end

        def call
          return lint if sentence.words.empty?
          return usage unless native?
          return local if sentence.words.first == 'local'

          exit EliNative.new(sentence.words.first).call
        end

        private

        def sentence = @sentence ||= Dude::Grammar::Sentence.new(@words)

        def native?
          sentence.filters.empty?
        end

        def lint
          blocks = Selection.new(@words, @registry).blocks
          check = Dude::Dudes::Checks::EliCheck.new(blocks, @registry.roster)
          puts check.lines
          exit 1 if check.failed?
        end

        def local
          session = Dude::Local::Session.current.name
          name = session || 'dude'
          path = Dude::Local::Resolver.path_of(name)
          abort missing(name, path, session) unless path && File.exist?(path)
          exit Dude::Eli.local(eli_argv(name, path))
        end

        def missing(name, path, session)
          return "no local at #{Dude::Homes.tilde(path)}" if path
          return Dude::Local::Block.missing(name) if session

          "no dude named #{name}"
        end

        def eli_argv(name, path)
          Dude::Dudes::Checks::EliArgv.new(@registry.roster).call(name, path)
        end
      end
    end
  end
end
