require 'json'

module Dude
  module Transcript
    class SiloRegistry
      class << self
        attr_writer :path

        def path
          @path || File.expand_path(
            '~/dude/silos/silo/.claude/skills/silo/silos.json'
          )
        end
      end

      def initialize(path = self.class.path)
        @path = path
        @roster = {}
        @doms = {}
        @removed_rows = {}
      end

      def load
        return unless File.exist?(@path)

        assign(JSON.load_file(@path))
      rescue JSON::ParserError, StandardError
        assign({})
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

      def retired
        Retired.new(@path).tap(&:load)
      end

      def plain_roster
        @roster.merge(shown_removed.reject { |_, row| row['fork'] })
      end

      def known_rows
        @roster.merge(shown_removed)
      end

      def known
        known_rows.keys
      end

      def silo_id(name)
        silo_data = @roster[name]
        silo_data&.dig('id')
      end

      def emoji(name)
        silo_data = @roster[name]
        silo_data&.dig('emoji')
      end

      private

      def assign(data)
        @all = data.dig('silos') || {}
        @all_doms = data.dig('doms') || {}
        @roster, @removed_rows = views(@all)
        @doms = @all_doms.reject { |_, row| row['removed'] }
      end

      def views(silos)
        gone, kept = silos.partition { |_, row| gone?(row) }
        [kept.to_h, gone.to_h]
      end

      def shown_removed = @removed_rows.reject { |_, row| dom_gone?(row) }

      def gone?(row)
        row['removed'] || dom_gone?(row)
      end

      def dom_gone?(row)
        @all_doms.dig(row['dom'], 'removed')
      end

      class Retired < SiloRegistry
        def known_rows
          @all
        end

        def doms
          @all_doms
        end

        private

        def gone?(row)
          row['removed']
        end

        def views(silos)
          kept, gone = super
          [gone, kept]
        end
      end
    end
  end
end
