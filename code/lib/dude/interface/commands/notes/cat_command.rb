require 'set'
require_relative '../../../env'
require_relative '../../../local/block'
require_relative '../../../local/body'
require_relative '../../../local/text'
require_relative '../../../local/caller_local'
require_relative '../../grammar/sentence'
require_relative 'section_command'
require_relative '../usage'
require_relative '../../../terminal'
require_relative '../../../files'
require_relative '../../../refusal'
require_relative '../../nobody'
require_relative '../../../dudes/lists/known'

module Dude
  module Interface
    module Commands
      module Notes
        class CatCommand
          Grammar = Interface::Grammar
          CallerLocal = Local::CallerLocal
          include Interface::Commands::Usage
          include Grammar
          include Local

          Nobody = Interface::Nobody
          Known = Dudes::Lists::Known
          FILES = %w[CLAUDE.md CLAUDE.local.md]
          SHAPES = [[Set.new(Body.words)], []]

          def self.shapes = SHAPES

          def initialize(words, registry)
            @words = words.drop(1)
            @registry = registry
          end

          def call
            return section if @words.any?
            return chain unless own.row?

            own_local
          end

          private

          def section
            return usage unless section?

            SectionCommand.new(@words, @registry).call
          end

          def section?
            command = Sentence.new(@words).command
            Body.words.include?(command)
          end

          def own = @own ||= CallerLocal.new(@registry)

          def own_local
            name = own.name
            path = own.path
            Terminal.abort Block.missing(name) unless path &&
              Files.exist?(path)

            Terminal.print Text.read(path)
          end

          def chain
            paths = files.uniq.select { |path| Files.file?(path) }
            nobody = Nobody.new(Known.new(@registry))
            raise Refusal, nobody.text if paths.empty? && nobody.none?

            print_files(paths)
          end

          def print_files(paths)
            paths.each_with_index do |path, index|
              Terminal.puts '' if index.positive?
              Terminal.puts "Contents of #{path}:", Text.read(path)
            end
          end

          def files
            [Env.claude, *folders].flat_map do |dir|
              FILES.map { |file| File.join(dir, file) }
            end
          end

          def folders = Location.new(Env.here).ancestors
        end
      end
    end
  end
end
