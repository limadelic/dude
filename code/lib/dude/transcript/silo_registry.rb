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
        @roster = data.dig('silos') || {}
        @doms = data.dig('doms') || {}
      end
    end
  end
end
