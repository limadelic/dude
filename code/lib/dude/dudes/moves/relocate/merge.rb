require_relative '../../../files'
require_relative '../bak'
require_relative '../../../terminal'

module Dude
  module Dudes
    module Moves
      module Relocate
        class Merge
          LOCAL = 'CLAUDE.local.md'

          def initialize(from, to, files: Files)
            @from = from
            @to = to
            @files = files
          end

          def call
            return unless @files.exist?(@from)
            return merge(@from, @to) if @files.exist?(@to)

            @files.mkdir_p(File.dirname(@to))

            @files.mv(@from, @to)
          end

          private

          def merge(from, to)
            @files.children(from).each do |name|
              entry(File.join(from, name), File.join(to, name))
            end
            @files.rmdir(from) if @files.empty?(from)
          end

          def entry(from, to)
            return @files.mv(from, to) unless @files.exist?(to)
            return merge(from, to) if [from, to].all? { real_folder?(_1) }

            keep(from, to)
          end

          def real_folder?(path)
            @files.directory?(path) && !@files.symlink?(path)
          end

          def keep(from, to)
            name = File.basename(to)
            bak = name == LOCAL ? Bak.aside(to) : Bak.free(to)
            @files.mv(from, name == LOCAL ? to : bak)
            Terminal.puts(
              "both had #{name}: the old one is #{File.basename(bak)}"
            )
          end
        end
      end
    end
  end
end
