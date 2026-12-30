require 'json'
require_relative '../parentage'
require_relative 'shape'
require_relative '../../env'
require_relative '../../files'
require_relative '../sleep/trash/rows'
require_relative 'saved'

module Dude
  module Dudes
    class Roster
      class Reader
        Parentage = Dudes::Parentage
        Rows = Dudes::Sleep::Trash::Rows
        Saved = Dudes::Roster::Saved
        Shape = Dudes::Roster::Shape
        OLD_ROSTER = '~/dude/silos/silo/.claude/skills/silo/silos.json'.freeze

        class << self
          attr_writer :path

          def path
            @path || roster_path
          end

          private

          def roster_path
            old = File.expand_path(OLD_ROSTER)
            new = File.join(Env.claude, 'dude', 'roster.json')
            Files.exist?(old) && !Files.exist?(new) ? old : new
          end
        end

        def initialize(path = nil,
          saved: Saved.new(path || self.class.path))
          @saved = saved
          @roster, @all = {}, {}
          @all_doms, @doms = {}, {}
          @removed_rows = {}
        end

        def load
          assign(@saved.read)
        end

        def roster
          @roster
        end

        def doms
          @doms
        end

        def removed
          @removed_rows.keys
        end

        def removed_rows
          @removed_rows
        end

        def trashed
          Rows.new.names
        end

        def trashed_rows
          Rows.new.rows.to_h { |row| [row['name'], row['roster']] }
        end

        def restorable
          removed + trashed
        end

        def retired
          Retired.new(saved: @saved).tap(&:load)
        end

        def all_doms
          @all_doms
        end

        def known_rows
          @roster.merge(@removed_rows)
        end

        def known
          known_rows.keys
        end

        def parentage
          Parentage.new(@all)
        end

        def dude_id(name)
          dude_data = @roster[name]
          dude_data&.dig('id')
        end

        def emoji(name)
          dude_data = @roster[name]
          dude_data&.dig('emoji')
        end

        private

        def assign(raw)
          data = Shape.new(raw).call
          @all = data.dig('dudes') || {}
          @all_doms = data.dig('doms') || {}
          @roster, @removed_rows = views(@all)
          @doms = @all_doms.reject { |_, row| row['removed'] }
        end

        def views(dudes)
          owner = Parentage.new(dudes)
          gone, kept = dudes.partition do |name, row|
            gone?(row, owner.dom(name))
          end
          [kept.to_h, gone.to_h]
        end

        def gone?(row, dom)
          row['removed'] || dom_gone?(dom)
        end

        def dom_gone?(dom)
          @all_doms.dig(dom, 'removed')
        end
      end
    end
  end
end

require_relative 'retired'
