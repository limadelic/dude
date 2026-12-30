require 'set'
require_relative '../../../env'
require_relative '../../../local/block'
require_relative '../../../local/body'
require_relative '../../../local/text'
require_relative '../../../helpers/caller_local'
require_relative '../../grammar/sentence'
require_relative 'section_command'
require_relative '../../../helpers/usage'
require_relative '../../../terminal'
require_relative '../../../files'
require_relative '../../../refusal'
require_relative '../../../dudes/nobody'
require_relative '../../../dudes/lists/known'

module Dude
  module Interface
    module Commands
      module Notes
        class CatCommand
          Grammar = Interface::Grammar
          CallerLocal = Helpers::CallerLocal
          include Helpers::Usage
          include Grammar
          include Local

          Nobody = Dudes::Nobody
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
            raise Refusal, nobody.text if paths.empty? && nobody.none?

            paths.each do |path|
              Terminal.puts "Contents of #{path}:",
                Text.read(path), ''
            end
          end

          def nobody = Nobody.new(Known.new(@registry))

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
