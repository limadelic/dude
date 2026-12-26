require 'fileutils'
require_relative '../bak'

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
            return unless File.exist?(@from)
            return merge(@from, @to) if File.exist?(@to)

            FileUtils.mkdir_p(File.dirname(@to))
            FileUtils.mv(@from, @to)
          end

          private

          def merge(from, to)
            Dir.children(from).each do |name|
              entry(File.join(from, name), File.join(to, name))
            end
            Dir.rmdir(from) if Dir.empty?(from)
          end

          def entry(from, to)
            return FileUtils.mv(from, to) unless File.exist?(to)
            return merge(from, to) if [from, to].all? { real_folder?(_1) }

            keep(from, to)
          end

          def real_folder?(path) = File.directory?(path) && !File.symlink?(path)

          def keep(from, to)
            name = File.basename(to)
            bak = name == LOCAL ? Bak.aside(to) : Bak.free(to)
            FileUtils.mv(from, name == LOCAL ? to : bak)
            puts "both had #{name}: the old one is #{File.basename(bak)}"
          end
        end
      end
    end
  end
end
