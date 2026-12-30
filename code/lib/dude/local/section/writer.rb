require_relative '../../files'
require_relative '../folder'
require_relative '../key/section'
require_relative '../resolver'
require_relative '../text'
require_relative 'block'
require_relative 'index'

module Dude
  module Local
    module Section
      class Writer
        Section = Key::Section
        ROOT = Resolver::ROOT
        HEADING = Index::HEADING

        def initialize(core, dudes)
          @core = core
          @dudes = dudes
        end

        def call
          return unless folder && Files.directory?(folder)

          text = Text.read(path)
          updated = replaced(text.lines).join
          Files.write(path, updated) unless updated == text
        end

        private

        def folder
          @folder ||= Folder.new(@core).path
        end

        def path
          File.join(folder, ROOT)
        end

        def replaced(lines)
          section = Section.new(lines, HEADING)
          return [*block, *lines] unless section.start

          lines[section.start...section.stop] = block
          lines
        end

        def block
          Block.new(@core, @dudes, folder).lines
        end
      end
    end
  end
end
