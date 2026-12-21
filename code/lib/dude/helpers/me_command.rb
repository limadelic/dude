require 'set'
require_relative '../local/block'
require_relative '../local/body'
require_relative '../local/resolver'
require_relative '../local/session'
require_relative '../local/text'
require_relative '../silo/parentage'
require_relative 'section_command'

module Dude
  module Helpers
    class MeCommand
      WORDS = [*Dude::Local::Body::HEADINGS.keys, 'whoami', 'cat']
      SHAPES = [[Set.new(WORDS)], []]

      def initialize(words, registry)
        @words = words
        @registry = registry
      end

      def call
        abort 'failed: no session' unless name
        abort Dude::Local::Block.missing(name) unless row && path

        answer
      end

      private

      def answer
        case verb.first
        when nil, 'whoami' then whoami
        when 'cat' then cat
        else section
        end
      end

      def name
        @name ||= session.name
      end

      def session
        Dude::Local::Session.new(ENV['CLAUDE_CODE_SESSION_ID'], claude)
      end

      def row = roster[name]

      def roster = @registry.roster

      def path
        @path ||= Dude::Local::Resolver.path_of(name)
      end

      def claude = "#{Dir.home}/.claude"

      def whoami
        puts name
        puts "dom: #{row['dom']}"
        puts "parent: #{parent}" if parent
        puts "local: #{path}"
      end

      def cat
        abort Dude::Local::Block.missing(name) unless File.exist?(path)

        print(Dude::Local::Text.read(path))
      end

      def parent = Dude::Silo::Parentage.new(roster).parent(name)

      def verb = @words.drop(1)

      def section
        SectionCommand.new(['silo', *name.split(' '), *verb], @registry).call
      end
    end
  end
end
