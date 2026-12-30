require_relative 'steps/parked'
require_relative 'settings_cleanup'
require_relative 'steps/bars'
require_relative 'state_files'
require_relative 'eviction'
require_relative 'steps/rest'

module Dude
  module Start
    class Uninstall
      class Steps
        RECORD = 'dude/settings.json'.freeze

        def initialize(home, dom)
          @home = home
          @dom = dom
        end

        def run(folder, notes)
          cleanup = SettingsCleanup.new(settings, record, folder)
          notes.concat(cleanup.run)
          dudes(folder, notes)
          notes.concat(Bars.new(@home, folder).run)
          state(folder, notes, keep(cleanup))
        end

        private

        def dudes(folder, notes)
          gone = Eviction.at(@home, folder, @dom, notes).run
          notes.concat(Parked.new(@home, folder, gone).run)
        end

        def state(folder, notes, keep)
          notes.concat(StateFiles.new(@home, folder, keep: keep).run)
          rest = Rest.new(@home)
          rest.tidy
          notes.concat(rest.run(notes))
        end

        def keep(cleanup) = cleanup.record_left? ? [RECORD] : []

        def settings = File.join(@home, 'settings.json')

        def record = File.join(@home, RECORD)
      end
    end
  end
end
