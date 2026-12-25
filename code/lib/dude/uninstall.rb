require 'tmpdir'
require_relative 'local/session'
require_relative 'uninstall/settings_cleanup'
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
    end

    def run
      folder = Dir.mktmpdir('dude_uninstall')
      stays = guarded(folder)
      puts "dude state went to #{folder}"
      puts line(stays)
    end

    private

    def guarded(folder)
      stays_of(folder)
    rescue StandardError => e
      warn "dude uninstall stopped: #{e.message}"
      ['the rest (uninstall stopped)']
    end

    def stays_of(folder)
      cleanup = SettingsCleanup.new(settings, record, folder)
      stays = cleanup.run + Dudes.new(@home, folder, @dom).run
      stays += StateFiles.new(@home, folder, keep: keep(cleanup)).run
      (stays + left_in_dude(stays)).uniq
    end

    def keep(cleanup) = cleanup.record_left? ? [RECORD] : []

    def left_in_dude(stays)
      dude = File.join(@home, 'dude')
      return [] unless Dir.exist?(dude)

      Dir.glob('**/*', File::FNM_DOTMATCH, base: dude).sort
        .select { File.file?(File.join(dude, _1)) }
        .map { "dude/#{_1}" }
        .reject { |rel| named?(rel, stays) }
    end

    def named?(rel, stays)
      stays.include?(rel) || stays.any? { |note| note.start_with?("#{rel} (") }
    end

    def line(stays)
      return NOTHING if stays.empty?

      "Stayed: #{(stays + ['your files and Claude Code']).join('; ')}"
    end

    def settings = File.join(@home, 'settings.json')

    def record = File.join(@home, RECORD)
  end
end
