require_relative '../../env'
require_relative '../../filters'
require_relative 'line_command'
require_relative '../../dudes/lists/session_colors'
require_relative '../../job/reader'
require_relative '../../local/block'
require_relative '../../local/body'
require_relative '../../local/resolver'
require_relative '../../grammar/sentence'
require_relative '../caller_local'
require_relative '../../terminal'

module Dude
  module Helpers
    module Notes
      class SectionCommand < LineCommand
        def call
          return (Terminal.puts "no #{word}" if super.empty?) unless bare?

          words = [Filters::NAMED, *caller_name.split(' '), verb]
          require_relative 'caller_section'
          CallerSection.new(words, @registry).call
        end

        private

        def bare? = terms.empty?

        def caller_name
          name = own.name
          Terminal.abort Dude::Local::Block::NO_SESSION unless name
          Terminal.abort Dude::Local::Block.missing(name) unless own.path

          name
        end

        def own = @own ||= CallerLocal.new(@registry)

        def owners = names

        def names = Selection.new(@words, @registry).dude_names

        def line(owner)
          path = Dude::Local::Resolver.path_of(owner)
          lines = Dude::Local::Body.new(path, verb).lines
          return "#{heading(owner)}\n#{lines.join}" if lines.any?

          "#{heading(owner)}\nno #{word}" if alone?
        end

        def heading(owner) = colors.tint(owner, session(owner))

        def session(owner) = @registry.roster.dig(owner, 'id')

        def colors
          @colors ||= Dude::Dudes::Lists::SessionColors.new(
            Dude::Job::Reader.new.call
          )
        end

        def alone? = terms.any? { |term| term.kind == Filters::NAMED }

        def word = verb == 'todo' ? 'todos' : verb

        def terms = Dude::Grammar::Sentence.new(@words).terms

        def id = Env.session

        def verb = Dude::Grammar::Sentence.new(@words).command
      end
    end
  end
end
