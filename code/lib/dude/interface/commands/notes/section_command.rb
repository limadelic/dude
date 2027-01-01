require_relative '../../../env'
require_relative '../../filters'
require_relative 'line_command'
require_relative 'list_edit'
require_relative '../../../dudes/lists/session_colors'
require_relative '../../../claude/job/reader'
require_relative '../../../local/block'
require_relative '../../../local/body'
require_relative '../../../local/section/items'
require_relative '../../../local/resolver'
require_relative '../../grammar/sentence'
require_relative '../../grammar/names/edit_name'
require_relative '../../../local/caller_local'
require_relative '../../../terminal'
require_relative '../../../local/section/global_part'
require_relative 'global'

module Dude
  module Interface
    module Commands
      module Notes
        class SectionCommand < LineCommand
          Grammar = Interface::Grammar
          CallerLocal = Local::CallerLocal
          LocalSection = Local::Section
          Items = LocalSection::Items
          GlobalPart = LocalSection::GlobalPart
          Selection = Interface::Target::Selection
          include Grammar
          NAMED = Filters::NAMED
          SessionColors = Dudes::Lists::SessionColors
          Reader = Claude::Job::Reader
          NO_FOLDER = Block::NO_FOLDER
          EditName = Grammar::Names::EditName

          def self.shapes = [['rm', :numbers], ['set', :number, :text], []]

          def self.heading(owner, session)
            SessionColors.new(Reader.new.call).tint(owner, session)
          end

          def call
            return ListEdit.new(@words, @registry).call if edit?
            return (Terminal.puts "no #{word}" if super.empty?) unless bare?
            return unnamed unless own.name

            own_section
          end

          def unnamed
            return read_own if global_lines.empty?

            local_part if local_lines.any?
            global_part
          end

          def own_section
            require_relative 'caller_section'
            words = [NAMED, *caller_name.split(' '), verb]
            return global_part if local_lines.empty? && global_lines.any?

            CallerSection.new(words, @registry).call
            global_part
          end

          def global_part
            return if global_lines.empty?

            Terminal.puts 'global'
            Terminal.puts global_lines.join
          end

          def global_lines
            global = Global.new
            GlobalPart.new([Body.section_of(verb)], local_lines, global).lines
          end

          def local_lines = Body.new(own.path, verb).lines

          private

          def bare? = terms.empty?

          def edit? = EditName.edit?(sentence.command, sentence.words.first)

          def sentence = Sentence.new(@words)

          def read_own
            file = own.path || Terminal.abort(NO_FOLDER)
            Terminal.puts Env.tilde(file)
            lines = lines_of(file)
            Terminal.puts(lines.any? ? lines.join : "no #{word}")
          end

          def local_part
            Terminal.puts Env.tilde(own.path)
            Terminal.puts lines_of(own.path).join
          end

          def lines_of(path)
            lines = Body.new(path, verb).lines
            verb == 'riley' ? lines : Items.new(lines).numbered
          end

          def caller_name
            name = own.name
            Terminal.abort Block.missing(name) unless own.path

            name
          end

          def own = @own ||= CallerLocal.new(@registry)

          def owners = names

          def names = Selection.new(@words, @registry).dude_names

          def line(owner)
            path = Resolver.path_of(owner)
            lines = lines_of(path)
            return "#{heading(owner)}\n#{lines.join}" if lines.any?

            "#{heading(owner)}\nno #{word}" if alone?
          end

          def heading(owner) = self.class.heading(owner, session(owner))

          def session(owner) = @registry.roster.dig(owner, 'id')

          def alone? = terms.any? { |term| term.kind == NAMED }

          def word = verb == 'todo' ? 'todos' : verb

          def terms = Sentence.new(@words).terms

          def id = Env.session

          def verb = Sentence.new(@words).command
        end
      end
    end
  end
end
