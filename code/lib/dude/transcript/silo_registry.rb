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
        @removed = []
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
        @removed
      end

      def retired
        Retired.new(@path).tap(&:load)
      end

      def removed_rows
        @removed_rows
      end

      def struck_roster = @roster.merge(@removed_rows)

      def known_rows
        @roster.merge(@removed_rows)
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
        @roster, @removed = views(@all)
        @removed_rows = removed_silos
        @doms = @all_doms.reject { |_, row| row['removed'] }
      end

      def views(silos)
        gone = silos.select { |_, row| gone?(row) }
        [silos.reject { |_, row| gone?(row) }, gone.keys]
      end

      def gone?(row)
        row['removed'] || dom_gone?(row)
      end

      def dom_gone?(row)
        @all_doms.dig(row['dom'], 'removed')
      end

      def removed_silos
        @all.select { |_, row| row['removed'] && !dom_gone?(row) }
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
          [silos.slice(*gone), kept.keys]
        end
      end
    end
  end
end
