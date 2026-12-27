require 'fileutils'
require_relative '../../local/session'
require_relative '../../settings/settings_file'
require_relative '../../status_line/section_builder'

module Dude
  module Display
    class Bar
      class State
        def initialize(
          path = File.join(Local::Session.home, 'dude', 'bar.json'),
          files: File, tools: FileUtils, store: Settings::SettingsFile.new(path)
        )
          @path = path
          @files = files
          @tools = tools
          @file = store
        end

        OFF_BY_DEFAULT = %w[pomo account].freeze
        ALIASES = { 'brain' => 'context' }.freeze

        def self.name_of(word) = ALIASES.fetch(word, word)
        def self.shown(name) = ALIASES.key(name) || name

        def names
          stored = order_of(@file.read)
          (stored & defaults) | defaults
        end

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

        def forget
          @files.delete(@path) if @files.exist?(@path)
        end

        def sort(named)
          order = named.empty? ? defaults : named | names
          data = @file.read.except('order')
          save(order == defaults ? data : data.merge('order' => order))
        end

        private

        def defaults = StatusLine::SectionBuilder::PIECES.keys

        def order_of(data)
          order = data&.fetch('order', nil)
          order.is_a?(Array) ? order : []
        end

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
          return forget if rest.empty?

          @tools.mkdir_p(File.dirname(@path))
          @file.write(rest)
        end
      end
    end
  end
end
