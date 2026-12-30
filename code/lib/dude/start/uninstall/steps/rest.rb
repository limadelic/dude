require_relative '../../../files'

module Dude
  module Start
    class Uninstall
      class Steps
        class Rest
          def initialize(home)
            @top = File.join(home, 'dude')
          end

          def tidy
            return if Files.symlink?(@top) || !Files.directory?(@top)

            Files.rmdir(@top) if Files.empty?(@top)
          end

          def run(notes)
            return [] unless Files.directory?(@top)

            found.reject { |path| named?(path, notes) }
          end

          private

          def found
            Files.all(File.join(@top, '**/*'))
              .map { _1.delete_prefix("#{@top}/") }.sort
              .select { Files.file?(File.join(@top, _1)) }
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
end
