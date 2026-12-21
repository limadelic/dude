require 'set'
require_relative '../local/body'
require_relative '../local/resolver'
require_relative '../local/session'
require_relative '../silo/parentage'
require_relative 'section_command'

module Dude
  module Helpers
    class MeCommand
      SHAPES = [[Set.new(Dude::Local::Body::HEADINGS.keys)], []]

      def initialize(words, registry)
        @words = words
        @registry = registry
      end

      def call
        abort 'failed: no session' unless name
        abort missing unless row && path

        verb.empty? ? whoami : section
      end

      private

      def name
        @name ||= session.name
      end

      def session
        Dude::Local::Session.new(ENV['CLAUDE_CODE_SESSION_ID'], claude)
      end

      def row = roster[name]

      def roster = @registry.roster

      def path
        @path ||= Dude::Local::Resolver.new({ 'name' => name }, claude).path
      end

      def claude = "#{Dir.home}/.claude"

      def missing = "No local for #{name}: ask silo to add your row."

      def whoami
        puts name
        puts "dom: #{row['dom']}"
        puts "parent: #{parent}" if parent
        puts "local: #{path}"
      end

      def parent = Dude::Silo::Parentage.new(roster).parent(name)

      def verb = @words.drop(1)

      def section
        SectionCommand.new(['silo', *name.split(' '), *verb], @registry).call
      end
    end
  end
end
