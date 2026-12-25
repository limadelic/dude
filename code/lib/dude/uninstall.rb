require 'tmpdir'
require_relative 'local/session'
require_relative 'uninstall/settings_cleanup'
require_relative 'uninstall/state_files'

module Dude
  class Uninstall
    NOTHING = 'Nothing of dude stayed.'.freeze
    RECORD = 'dude/settings.json'.freeze

    def self.run = new(Local::Session.home).run

    def initialize(home)
      @home = home
    end

    def run
      folder = Dir.mktmpdir('dude_uninstall')
      stays = stays_of(folder)
      report_folder(folder)
      puts line(stays)
    end

    private

    def stays_of(folder)
      cleanup = SettingsCleanup.new(settings, record, folder)
      notes = cleanup.run
      kept = StateFiles.new(@home, folder, keep: keep(cleanup)).run
      (notes + kept + left_in_dude).uniq
    end

    def keep(cleanup) = cleanup.record_left? ? [RECORD] : []

    def left_in_dude
      dude = File.join(@home, 'dude')
      return [] unless Dir.exist?(dude)

      Dir.glob('**/*', File::FNM_DOTMATCH, base: dude).sort
        .select { File.file?(File.join(dude, _1)) }
        .map { "dude/#{_1}" }
    end

    def report_folder(folder)
      return Dir.rmdir(folder) if Dir.empty?(folder)

      puts "dude state went to #{folder}"
    end

    def line(stays)
      return NOTHING if stays.empty?

      "Stayed: #{(stays + ['your files and Claude Code']).join('; ')}"
    end

    def settings = File.join(@home, 'settings.json')

    def record = File.join(@home, RECORD)
  end
end
