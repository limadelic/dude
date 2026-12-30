require_relative '../../claude/settings/settings_file'
require_relative '../../dudes/roster/lock'
require_relative '../../dudes/roster/shape'
require_relative '../../files'
require_relative 'git_check'
require_relative 'mover'

module Dude
  module Start
    class Uninstall
      class RosterFile
        include Claude::Settings
        Lock = Dude::Dudes::Roster::Lock
        Shape = Dude::Dudes::Roster::Shape
        PATH = 'dude/roster.json'.freeze

        def initialize(
          home, folder,
          lock: Lock.new(File.join(home, PATH))
        )
          @path = File.join(home, PATH)
          @folder = folder
          @lock = lock
        end

        def rows = section('dudes')

        def doms = section('doms').to_h.select { _2.is_a?(Hash) }

        def stop(gone, leaving)
          return [] unless Files.exist?(@path)
          return ["#{PATH} (a link, not a file)"] if Files.symlink?(@path)
          return [PATH] unless movable?(gone, leaving)
          return if emptied?(gone, leaving, read)

          ["#{PATH} (cannot copy)"] unless copy
        end

        def run(gone, leaving)
          return moved unless Files.exist?(@path)

          @lock.hold { clear(gone, leaving) }
        end

        private

        def clear(gone, leaving)
          data = read
          return moved if emptied?(gone, leaving, data)

          cut(gone, leaving, data)
        end

        def movable?(gone, leaving)
          (gone + leaving).any? && !read.nil? && !GitCheck.new.tracked?(@path)
        end

        def section(key)
          read&.fetch(key, {})
        end

        def emptied?(gone, leaving, data)
          data.fetch('dudes', {}).keys.all? { gone.include?(_1) } &&
            data.fetch('doms', {}).keys.all? { leaving.include?(_1) } &&
            data.except('dudes', 'doms').values.all? { empty_list?(_1) }
        end

        def empty_list?(value)
          (value.is_a?(Array) || value.is_a?(Hash)) && value.empty?
        end

        def moved
          return [] if Mover.move(@path, File.join(@folder, PATH))

          ["#{PATH} (cannot move)"]
        end

        def cut(gone, leaving, data)
          store(pruned(data, gone, leaving))
        rescue SystemCallError
          ["#{PATH} (cannot write)"]
        end

        def pruned(data, gone, leaving)
          dudes = data.fetch('dudes', {}).except(*gone)
          doms = data.fetch('doms', {}).except(*leaving)
          data.merge('dudes' => dudes, 'doms' => doms)
        end

        def store(data)
          SettingsFile.new(@path).write(data)
          []
        end

        def copy
          Files.mkdir_p(File.dirname(copy_path))
          Files.cp(@path, copy_path)
          true
        rescue SystemCallError
          false
        end

        def copy_path = File.join(@folder, PATH)

        def read
          return {} unless Files.exist?(@path)

          data = Shape.new(parsed).call
          data if valid?(data)
        end

        def parsed = Files.data(Files.text(@path))

        def valid?(data)
          data.is_a?(Hash) && %w[dudes doms].all? do |key|
            data.fetch(key, {}).is_a?(Hash)
          end
        end
      end
    end
  end
end
