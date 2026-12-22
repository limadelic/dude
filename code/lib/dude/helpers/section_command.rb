require_relative 'line_command'
require_relative '../local/block'
require_relative '../local/body'
require_relative '../local/resolver'
require_relative '../local/session'
require_relative '../sentence'

module Dude
  module Helpers
    class SectionCommand < LineCommand
      def call
        return super unless bare?

        words = ['silo', *caller_name.split(' '), verb]
        SectionCommand.new(words, @registry).call
      end

      private

      def bare? = Dude::Sentence.new(@words).terms.empty?

      def caller_name
        name = session.name
        abort 'failed: no session' unless name
        abort Dude::Local::Block.missing(name) unless row?(name)

        name
      end

      def session
        id = ENV['CLAUDE_CODE_SESSION_ID']
        Dude::Local::Session.new(id, "#{Dir.home}/.claude")
      end

      def row?(name) = @registry.roster[name] && Dude::Local::Resolver.path_of(name)

      def owners = names

      def names = Selection.new(@words, @registry).silo_names

      def line(owner)
        path = Dude::Local::Resolver.path_of(owner)
        lines = Dude::Local::Body.new(path, verb).lines
        "#{owner}\n#{lines.join}" if lines.any?
      end

      def verb = Dude::Sentence.new(@words).command
    end
  end
end
