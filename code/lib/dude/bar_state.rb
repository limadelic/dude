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

    def names = StatusLine::SectionBuilder::PIECES.keys

    def states
      table = pieces
      names.to_h { |name| [name, table[name] != false] }
    end

    def enabled
      states.filter_map { |name, on| name if on }
    end

    def valid?
      !@file.read.nil?
    end

    def set(name, on)
      data = @file.read
      table = pieces_of(data)
      return if (table[name] != false) == on

      table = on ? table.except(name) : table.merge(name => false)
      save(data.merge('pieces' => table))
    end

    private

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
