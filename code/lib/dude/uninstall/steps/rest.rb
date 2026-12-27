module Dude
  class Uninstall
    class Steps
      class Rest
        def initialize(home, files = File, dirs = Dir)
          @top = File.join(home, 'dude')
          @files = files
          @dirs = dirs
        end

        def tidy
          return if @files.symlink?(@top) || !@dirs.exist?(@top)

          @dirs.rmdir(@top) if @dirs.empty?(@top)
        end

        def run(notes)
          return [] unless @dirs.exist?(@top)

          found.reject { |path| named?(path, notes) }
        end

        private

        def found
          @dirs.glob('**/*', File::FNM_DOTMATCH, base: @top).sort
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
