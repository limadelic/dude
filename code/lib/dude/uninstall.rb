require 'tmpdir'
require_relative 'local/session'
require_relative 'uninstall/parked'
require_relative 'uninstall/settings_cleanup'
require_relative 'uninstall/bars'
require_relative 'uninstall/state_files'
require_relative 'uninstall/dudes'

module Dude
  class Uninstall
    NOTHING = 'Nothing of dude stayed.'.freeze
    RECORD = 'dude/settings.json'.freeze

    def self.run
      new(Local::Session.home, File.join(Dir.home, 'dom')).run
    end

    def initialize(home, dom = File.join(Dir.home, 'dom'))
      @home = home
      @dom = dom
      @notes = []
    end

    def run
      folder = Dir.mktmpdir('dude_uninstall')
      guarded(folder)
      puts "dude state went to #{folder}"
      puts line
    end

    private

    def guarded(folder)
      stays_of(folder)
    rescue StandardError => e
      warn "dude uninstall stopped: #{e.message}"
      @notes << 'the rest (uninstall stopped)'
    end

    def stays_of(folder)
      cleanup = SettingsCleanup.new(settings, record, folder)
      @notes.concat(cleanup.run)
      gone = Dudes.new(@home, folder, @dom, @notes).run
      @notes.concat(Parked.new(@home, folder, gone).run)
      rest(folder, cleanup)
    end

    def rest(folder, cleanup)
      @notes.concat(Bars.new(@home, folder).run)
      @notes.concat(StateFiles.new(@home, folder, keep: keep(cleanup)).run)
      @notes.concat(left_in_dude)
    end

    def keep(cleanup) = cleanup.record_left? ? [RECORD] : []

    def left_in_dude
      dude = File.join(@home, 'dude')
      return [] unless Dir.exist?(dude)

      Dir.glob('**/*', File::FNM_DOTMATCH, base: dude).sort
        .select { File.file?(File.join(dude, _1)) }
        .reject { _1.start_with?('off/') }
        .map { "dude/#{_1}" }
        .reject { named?(_1) }
    end

    def named?(rel)
      @notes.include?(rel) || @notes.any? { _1.start_with?("#{rel} (") }
    end

    def line
      return NOTHING if @notes.empty?

      "Stayed: #{(@notes.uniq + ['your files and Claude Code']).join('; ')}"
    end

    def settings = File.join(@home, 'settings.json')

    def record = File.join(@home, RECORD)
  end
end
