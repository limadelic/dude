require_relative '../../../../env'
require_relative '../../../../files'
require_relative '../../../roster'

module Dude
  module Dudes
    module Moves
      class Trash
        module Fork
          class Notes
            include Files

            FILE = 'CLAUDE.md'

            def initialize(name, home = nil, roster = Roster.new)
              @name = name
              @home = home
              @roster = roster
            end

            def call
              return unless @home

              @roster.forks(@name).each { |row| copy(row['id']) }
            end

            def back
              @roster.forks(@name).each do |row|
                move(row['id']) if same?(row['id'])
              end
            end

            def move(id)
              folder = File.join(Env.forks, id)
              Files.mv(folder, Files.mktmpdir) if Files.exist?(folder)
            end

            def rename(from, to)
              folder = File.join(Env.forks, from)
              return unless Files.exist?(folder)

              Files.mv(folder, File.join(Env.forks, to))
            rescue Gone
              nil
            end

            private

            def copy(id)
              return unless Files.exist?(source)
              return if Files.exist?(target(id))

              Files.mkdir_p(File.join(Env.forks, id))
              Files.cp(source, target(id))
            end

            def same?(id)
              return false unless @home && Files.exist?(source)
              return false unless Files.exist?(target(id))

              Files.read(target(id)) == Files.read(source)
            end

            def source = File.join(@home, FILE)

            def target(id) = File.join(Env.forks, id, FILE)
          end
        end
      end
    end
  end
end
