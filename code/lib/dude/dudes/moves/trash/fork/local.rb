require_relative '../../../../files'
require_relative '../../../birth/forks/local_path'
require_relative '../../../parentage'
require_relative '../../../place'
require_relative 'home'

module Dude
  module Dudes
    module Moves
      class Trash
        module Fork
          class Local
            LocalPath = Dudes::Birth::Forks::LocalPath
            Home = Trash::Fork::Home
            Parentage = Dudes::Parentage
            Place = Dudes::Place
            MARK = Parentage::MARK
            ROOT = 'CLAUDE.local.md'

            def initialize(name, home = Home.new(name))
              @parent, @fork = name.split(MARK, 2)
              @home = home
            end

            def take(trash)
              return unless @fork

              from = @home.source
              return unless from

              Files.mv(LocalPath.path(from, @fork), spot(trash))
              Files.rmdir(from) if dead_home?(from)
            end

            def give(trash)
              return unless @fork

              to = @home.target
              put(File.join(trash, ROOT), to) if to
            end

            private

            def dead_home?(from)
              @home.gone? && Place.home_of?(from, @parent) && Files.empty?(from)
            end

            def spot(trash)
              to = File.join(trash, ROOT)
              Files.exist?(to) ? Files.mktmpdir : to
            end

            def put(from, to)
              return unless Files.exist?(from)

              Files.mkdir_p(to)
              aside(to)
              Files.mv(from, LocalPath.path(to, @fork))
              retitle(LocalPath.path(to, @fork))
            end

            def aside(folder)
              to = LocalPath.path(folder, @fork)
              Files.mv(to, Files.mktmpdir) if Files.exist?(to)
            end

            def retitle(path)
              text = Files.read(path, encoding: 'UTF-8')
              return unless text.valid_encoding?

              old = /\A# \S+#{MARK}#{Regexp.escape(@fork)}\n/
              changed = text.sub(old) { "# #{@parent}#{MARK}#{@fork}\n" }
              Files.write(path, changed) unless changed == text
            end
          end
        end
      end
    end
  end
end
