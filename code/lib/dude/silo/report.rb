require_relative '../loops/agents'
require_relative '../local/resolver'
require_relative '../local/text'

module Dude
  module Silo
    class Report
      def initialize(name)
        @name = name
      end

      def call
        @call ||= [state_line, local_line, index_line].compact
      end

      def ok?
        call.all? { |line| line.start_with?('ok ') }
      end

      private

      def state_line
        return "bad state: no session named #{@name}" unless row

        "ok state: #{row['state'] || row['status']} pid #{row['pid']}"
      end

      def local_line
        return 'bad local: none' unless path
        return "ok local: #{path}" if File.exist?(path)

        "bad local: #{path} (missing)"
      end

      def index_line
        return unless resolver.fork
        return 'bad index: no row in none' unless parent_dir
        return "bad index: no row in #{parent_file}" unless key

        "ok index: #{parent_file}:#{line_of(key)}"
      end

      def key
        indexed = resolver.index(parent_dir)
        [@name, resolver.fork].find { |candidate| indexed.key?(candidate) }
      end

      def parent_file = File.join(parent_dir, Local::Resolver::ROOT)

      def line_of(key)
        lines = Local::Text.read(parent_file).lines
        lines.index { |text| text.start_with?("- #{key}: ") } + 1
      end

      def path
        resolver.path
      end

      def parent_dir
        resolver.parent
      end

      def row
        @row = find_row unless defined?(@row)
        @row
      end

      def find_row
        Loops::Agents.new.rows('--all').find { |candidate| candidate['name'] == @name }
      end

      def resolver
        @resolver ||= Local::Resolver.new(input, "#{Dir.home}/.claude")
      end

      def input
        { 'session_id' => row&.dig('sessionId'), 'cwd' => row&.dig('cwd') }
      end
    end
  end
end
