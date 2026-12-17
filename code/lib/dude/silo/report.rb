require_relative '../loops/agents'
require_relative '../local/resolver'
require_relative '../local/text'
require_relative '../local/warnings'

module Dude
  module Silo
    class Report
      def initialize(name)
        @name = name
      end

      def call
        @call ||= [state_line, local_line, size_line, index_line].compact
      end

      def ok?
        call.all? { |line| line.start_with?('ok ') }
      end

      private

      def state_line
        return "bad state: no session named #{@name}" if rows.empty?
        return bad_rows if rows.size > 1

        "ok state: #{row['state'] || row['status']} pid #{row['pid']}"
      end

      def local_line
        return 'bad local: none' unless path
        return "ok local: #{path}" if File.exist?(path)

        "bad local: #{path} (missing)"
      end

      def size_line
        return unless path && File.exist?(path)

        count = Local::Text.read(path).lines.size
        cap = Local::Warnings::MAX_LINES
        "#{count <= cap ? 'ok' : 'bad'} size: #{count}/#{cap}"
      end

      def index_line
        return unless fork
        return 'bad index: no row in none' unless parent_dir
        return "bad index: no row in #{parent_file}" unless key

        "ok index: #{parent_file}:#{line_of(key)}"
      end

      def key
        indexed = resolver.index(parent_dir)
        [@name, fork].find { |candidate| indexed.key?(candidate) }
      end

      def parent_file = File.join(parent_dir, Local::Resolver::ROOT)

      def line_of(key)
        text = Local::Text.read(parent_file)
        match = text.match(Local::Resolver::LOCALS)
        before = text[0, match.begin(1)].count("\n")
        index = match[1].lines.index { |line| line.start_with?("- #{key}: ") }
        before + index + 1
      end

      def bad_rows
        "bad state: #{rows.size} sessions named #{@name} (pids #{pids})"
      end

      def fork
        @name[Local::Resolver::FORK, 1]
      end

      def path
        resolver.path
      end

      def parent_dir
        resolver.parent
      end

      def pids
        rows.map { |candidate| candidate['pid'] }.join(', ')
      end

      def row
        rows.first
      end

      def rows
        @rows ||= Loops::Agents.new.rows('--all').select do |candidate|
          candidate['name'] == @name
        end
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
