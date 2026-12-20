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
        @all_doms = data.dig('doms') || {}
        @roster, @removed = views(data.dig('silos') || {})
        @doms = @all_doms.reject { |_, row| row['removed'] }
      end

      def views(silos)
        gone = silos.select { |_, row| gone?(row) }
        [silos.reject { |_, row| gone?(row) }, gone.keys]
      end

      def gone?(row)
        row['removed'] || @all_doms.dig(row['dom'], 'removed')
      end
    end
  end
end
