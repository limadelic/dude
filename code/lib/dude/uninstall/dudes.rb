require 'fileutils'
require_relative '../homes'
require_relative 'git_check'
require_relative 'links'
require_relative 'live'
require_relative 'mover'
require_relative 'own_text'
require_relative 'job_orders'
require_relative 'leftover'
require_relative 'real_path'
require_relative 'roster_file'

module Dude
  class Uninstall
    class Dudes
      def self.live = Live.rows

      def initialize(home, folder, dom, notes)
        @home = home
        @folder = folder
        @dom = dom
        @roster = RosterFile.new(home, folder)
        @notes = notes
      end

      def run
        return symlinked if File.symlink?(dudes)

        rows = @roster.rows || {}
        gone = sort(rows)
        @notes.concat(@roster.run(gone.keys))
        finish(rows, gone)
      end

      private

      def symlinked
        @notes.concat(['dudes', *@roster.run([])])
        []
      end

      def finish(rows, gone)
        @notes.concat(Leftover.new(@home, @notes).run(rows))
        tidy
        gone.keys
      end

      def dudes = File.join(@home, 'dudes')

      def homes(rows)
        rows.values.to_h { [home_of(_1), RealPath.of(home_of(_1))] }
      end

      def live = @live ||= self.class.live

      def sort(rows)
        @links = Links.new(@dom, @folder, homes(rows))
        gone = {}
        rows.each { |name, row| sort_one(name, row, gone) }
        sweeps(gone, rows)
        gone
      end

      def sort_one(name, row, gone)
        home = home_of(row)
        return gone[name] = row if absent?(home)

        reason = stay_reason(name, row, home)
        return @notes << note(home, reason) if reason

        move_home(name, row, home, gone)
      end

      def move_home(name, row, home, gone)
        return gone[name] = row if Mover.move(home, folder_home(name))

        @notes << note(home, 'cannot move')
      end

      def sweeps(gone, rows)
        stayed = rows.except(*gone.keys).values
        @notes.concat(@links.run(texts(gone.values), texts(stayed)))
        @notes.concat(orders(gone).run) if gone.any?
      end

      def texts(rows) = rows.map { home_of(_1) }

      def orders(gone)
        ids = gone.values.filter_map { _1['id'] }
        JobOrders.new(@home, @folder, ids)
      end

      def stay_reason(name, row, home)
        shape_reason(name, row, home) || state_reason(name, row, home) ||
          (GitCheck::REASON if GitCheck.new.tracked?(home))
      end

      def shape_reason(name, row, home)
        return 'no home in the roster' if home.empty?
        return 'not a .claude/dudes home' unless dudes_home?(name, home)
        return 'a link, not a folder' if File.symlink?(home)
        return 'not a folder' unless File.directory?(home)

        'has your own text' unless OwnText.new(home, name, row['dom']).dude?
      end

      def state_reason(name, row, home)
        return 'claude agents cannot run' unless live

        'runs now' if live.any? { runs?(_1, name, row, home) }
      end

      def runs?(job, name, row, home)
        return false if job['state'] == 'stopped'

        job['name'] == name || same_session?(job, row) ||
          inside?(job['cwd'], home)
      end

      def same_session?(job, row)
        !row['id'].nil? && [job['id'], job['sessionId']].include?(row['id'])
      end

      def inside?(cwd, home)
        return false if cwd.nil?

        path = RealPath.of(cwd) || cwd
        top = RealPath.of(home) || home
        path == top || path.start_with?("#{top}/")
      end

      def absent?(home)
        !home.empty? && !File.exist?(home) && !File.symlink?(home)
      end

      def note(home, reason) = "#{home} (#{reason})"

      def folder_home(name) = File.join(@folder, 'dudes', name)

      def home_of(row) = row.is_a?(Hash) ? row['home'].to_s : ''

      def dudes_home?(name, home)
        root = File.dirname(File.dirname(File.dirname(home)))
        Homes.make(root, name) == home
      end

      def tidy
        Dir.rmdir(dudes) if Dir.exist?(dudes) && Dir.empty?(dudes)
      end
    end
  end
end
