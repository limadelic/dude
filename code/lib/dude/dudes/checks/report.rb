require_relative '../../loops/agents'
require_relative '../../local/resolver'
require_relative 'eli'
require_relative 'eli_argv'
require_relative '../sleep/parked'
require_relative '../../env'
require_relative '../../files'

module Dude
  module Dudes
    def self.report(...) = Checks.report(...)

    module Checks
      def self.report(...) = Report.new(...)

      class Report
        Resolver = Local::Resolver
        ROOT = Resolver::ROOT
        FORK = Resolver::FORK
        Agents = Loops::Agents
        Parked = Sleep::Parked

        NO_LOCAL = 'no local: a session at ~ has no local by rule'
        HOME_LOCAL = /\ACLAUDE\.local.*\.md\z/

        def initialize(name, roster)
          @name = name
          @roster = roster
        end

        def call
          @call ||= [state_line, local_line, eli_line, index_line].compact
        end

        def ok?
          call.all? { |line| line.start_with?('ok ') || line == NO_LOCAL }
        end

        private

        def state_line
          return 'ok state: off' if rows.empty? && parked?
          return "bad state: no session named #{@name}" if rows.empty?
          return bad_rows if rows.size > 1

          "ok state: #{row['state'] || row['status']} pid #{row['pid']}"
        end

        def local_line
          return 'bad local: none' unless path
          return NO_LOCAL if home_local?
          return "ok local: #{path}" if Files.exist?(path)

          "bad local: #{path} (missing)"
        end

        def home_local?
          return false unless path

          File.dirname(path) == Env.home &&
            File.basename(path).match?(HOME_LOCAL)
        end

        def eli_line
          return if home_local?
          return unless path && Files.exist?(path)

          Eli.new(EliArgv.new(@roster).call(@name, path)).call
        end

        def index_line
          return unless fork
          return 'bad index: no row in none' unless parent_dir
          return "ok index: #{where(key)}" if key

          "bad index: no row in #{parent_file}"
        end

        def key
          resolver.indexed_key(parent_dir)
        end

        def where(row)
          "#{parent_file}:#{resolver.line(row, parent_dir)}"
        end

        def parent_file = File.join(parent_dir, ROOT)

        def parked?
          Parked.new.read.key?(@name)
        end

        def bad_rows
          "bad state: #{rows.size} sessions named #{@name} (pids #{pids})"
        end

        def fork
          @name[FORK, 1]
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
          @rows ||= Agents.new.rows('--all').select do |candidate|
            candidate['name'] == @name
          end
        end

        def resolver
          @resolver ||= Resolver.new(input, Env.claude)
        end

        def input
          { 'session_id' => row&.dig('sessionId'), 'cwd' => row&.dig('cwd') }
        end
      end
    end
  end
end
