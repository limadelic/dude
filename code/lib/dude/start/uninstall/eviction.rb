require_relative 'roster_file'
require_relative 'eviction/disk'
require_relative 'eviction/stay'
require_relative 'eviction/sweep'

module Dude
  module Start
    class Uninstall
      class Eviction
        def self.at(home, folder, dom, notes)
          roster = RosterFile.new(home, folder)
          sweep = Sweep.new(home, folder, dom, notes, roster)
          new(notes, roster, sweep, Disk.new(home, folder))
        end

        def initialize(notes, roster, sweep, disk, stay = Stay.new)
          @notes = notes
          @roster = roster
          @sweep = sweep
          @disk = disk
          @stay = stay
        end

        def run
          return symlinked if @disk.linked?

          sort(@roster.rows || {})
        end

        private

        def sort(rows)
          gone = rows.select { |name, row| goes?(name, row, rows) }
          @sweep.run(rows, gone)
          @disk.tidy
          gone.keys
        end

        def symlinked
          @notes.concat(['dudes', *@roster.stop([], [])])
          []
        end

        def goes?(name, row, rows)
          home = home_of(row)
          return true if @disk.absent?(home)

          reason = @stay.reason(name, home, rows) || stuck(name, home)
          @notes << "#{home} (#{reason})" if reason
          reason.nil?
        end

        def stuck(name, home)
          'cannot move' unless @disk.move(name, home)
        end

        def home_of(row) = row.is_a?(Hash) ? row['home'].to_s : ''
      end
    end
  end
end
