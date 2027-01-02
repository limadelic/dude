require_relative '../../files'
require_relative '../../env'
require_relative '../../claude/settings/settings_file'
require_relative 'line/section_builder'

module Dude
  module Interface
    class Bar
      class State
        include Claude::Settings
        PIECES = Line::SectionBuilder::PIECES

        def initialize(
          path = File.join(Env.claude, 'dude', 'bar.json'),
          store: SettingsFile.new(path)
        )
          @path = path
          @file = store
        end

        OFF_BY_DEFAULT = %w[pomo account].freeze
        ALIASES = { 'brain' => %w[context], 'usage' => %w[sun moon] }.freeze

        def self.expand(word) = ALIASES.fetch(word, [word])
        def self.shown(name) = ALIASES.key([name]) || name

        PICK = PIECES.keys.map { shown(_1) }.freeze

        def self.no_piece(name)
          "no piece named #{name}, pick from: #{PICK.join(', ')}"
        end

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

        def set(name, on) = @file.hold { write_piece(name, on) }

        def forget = @file.hold { drop }

        def sort(named) = @file.hold { write_order(named) }

        private

        def write_piece(name, on)
          data = @file.read
          return if on?(pieces_of(data), name) == on

          table = pieces_of(data).except(name)
          table = table.merge(name => on) unless on == default?(name)
          save(data.merge('pieces' => table))
        end

        def write_order(named)
          order = named.empty? ? defaults : named | names
          data = @file.read.except('order')
          save(order == defaults ? data : data.merge('order' => order))
        end

        def defaults = PIECES.keys

        def order_of(data)
          (data&.fetch('order', nil) || []).flat_map { State.expand(_1) }
        end

        def on?(table, name)
          table.fetch(name) { default?(name) } != false
        end

        def default?(name) = !OFF_BY_DEFAULT.include?(name)

        def pieces
          pieces_of(@file.read)
        end

        def pieces_of(data)
          table = data&.fetch('pieces', nil) || {}
          table.flat_map { |name, on| State.expand(name).map { [_1, on] } }.to_h
        end

        def save(data)
          rest = data.reject { |key, value| key == 'pieces' && value.empty? }
          return drop if rest.empty?

          Files.mkdir_p(File.dirname(@path))
          @file.write(rest)
        end

        def drop
          Files.delete(@path) if Files.exist?(@path)
        end
      end
    end
  end
end
