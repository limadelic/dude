require_relative '../../../files'
require_relative '../bak'
require_relative '../../../terminal'

module Dude
  module Dudes
    module Moves
      module Relocate
        class Merge
          LOCAL = 'CLAUDE.local.md'

          def initialize(from, to)
            @from = from
            @to = to
          end

          def call
            return unless Files.exist?(@from)
            return merge(@from, @to) if Files.exist?(@to)

            Files.mkdir_p(File.dirname(@to))

            Files.mv(@from, @to)
          end

          private

          def merge(from, to)
            Files.children(from).each do |name|
              entry(File.join(from, name), File.join(to, name))
            end
            Files.rmdir(from) if Files.empty?(from)
          end

          def entry(from, to)
            return Files.mv(from, to) unless Files.exist?(to)
            return merge(from, to) if [from, to].all? { real_folder?(_1) }

            keep(from, to)
          end

          def real_folder?(path)
            Files.directory?(path) && !Files.symlink?(path)
          end

          def keep(from, to)
            name = File.basename(to)
            bak = name == LOCAL ? Bak.aside(to) : Bak.free(to)
            Files.mv(from, name == LOCAL ? to : bak)
            Terminal.puts(
              "both had #{name}: the old one is #{File.basename(bak)}"
            )
          end
        end
      end
    end
  end
end
