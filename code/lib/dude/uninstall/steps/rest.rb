require_relative '../../files'

module Dude
  class Uninstall
    class Steps
      class Rest
        def initialize(home, files = Files)
          @top = File.join(home, 'dude')
          @files = files
        end

        def tidy
          return if @files.symlink?(@top) || !@files.directory?(@top)

          @files.rmdir(@top) if @files.empty?(@top)
        end

        def run(notes)
          return [] unless @files.directory?(@top)

          found.reject { |path| named?(path, notes) }
        end

        private

        def found
          @files.glob('**/*', File::FNM_DOTMATCH, base: @top).sort
            .select { @files.file?(File.join(@top, _1)) }
            .reject { _1.start_with?('off/') }
            .map { "dude/#{_1}" }
        end

        def named?(path, notes)
          notes.any? { _1 == path || _1.start_with?("#{path} (") }
        end
      end
    end
  end
end
