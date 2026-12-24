require 'fileutils'
require_relative 'local/session'
require_relative 'settings_file'
require_relative 'status_line/section_builder'

module Dude
  class BarState
    def initialize(path = File.join(Local::Session.home, 'dude', 'bar.json'))
      @path = path
      @file = SettingsFile.new(path)
    end

    OFF_BY_DEFAULT = %w[pomo account].freeze

    def names = StatusLine::SectionBuilder::PIECES.keys

    def states
      table = pieces
      names.to_h { |name| [name, on?(table, name)] }
    end

    def enabled
      states.filter_map { |name, on| name if on }
    end

    def valid?
      !@file.read.nil?
    end

    def set(name, on)
      data = @file.read
      return if on?(pieces_of(data), name) == on

      table = pieces_of(data).except(name)
      table = table.merge(name => on) unless on == default?(name)
      save(data.merge('pieces' => table))
    end

    private

    def on?(table, name)
      table.fetch(name) { default?(name) } != false
    end

    def default?(name) = !OFF_BY_DEFAULT.include?(name)

    def pieces
      pieces_of(@file.read)
    end

    def pieces_of(data)
      table = data&.fetch('pieces', nil)
      table.is_a?(Hash) ? table : {}
    end

    def save(data)
      rest = data.reject { |key, value| key == 'pieces' && value.empty? }
      return File.delete(@path) if rest.empty?

      FileUtils.mkdir_p(File.dirname(@path))
      @file.write(rest)
    end
  end
end
