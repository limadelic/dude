require_relative 'line_command'
require_relative '../local/block'
require_relative '../local/body'
require_relative '../local/resolver'
require_relative '../sentence'
require_relative '../silo/paint'
require_relative '../silo/session_colors'
require_relative 'caller_local'

module Dude
  module Helpers
    class SectionCommand < LineCommand
      def call
        return super unless bare?

        words = ['silo', *caller_name.split(' '), verb]
        CallerSection.new(words, @registry).call
      end

      private

      def bare? = Dude::Sentence.new(@words).terms.empty?

      def caller_name
        name = own.name
        abort 'failed: no session' unless name
        abort Dude::Local::Block.missing(name) unless own.path

        name
      end

      def own = @own ||= CallerLocal.new(@registry)

      def owners = names

      def names = Selection.new(@words, @registry).silo_names

      def line(owner)
        path = Dude::Local::Resolver.path_of(owner)
        lines = Dude::Local::Body.new(path, verb).lines
        "#{heading(owner)}\n#{lines.join}" if lines.any?
      end

      def heading(owner) = owner

      def id = ENV['CLAUDE_CODE_SESSION_ID']

      def verb = Dude::Sentence.new(@words).command
    end

    class CallerSection < SectionCommand
      private

      def heading(owner)
        colors = Dude::Silo::SessionColors.new([Dude::Silo::Paint.job_of(id)].compact)
        colors.tint(owner, id)
      end
    end
  end
end
