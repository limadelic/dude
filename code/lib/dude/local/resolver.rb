require_relative 'session'

module Dude
  module Local
    class Resolver
      FORK = / ⑂ (.+)\z/
      ROOT = 'CLAUDE.local.md'
      LOCALS = /^# Locals\n(.*?)(?=^# |\z)/m

      def initialize(input, claude)
        @input = input
        @claude = claude
      end

      def path
        indexed(name) || fork_local || File.join(home, ROOT)
      end

      private

      def name
        Session.new(@input['session_id'], @claude).name.to_s
      end

      def fork
        name[FORK, 1]
      end

      def fork_local
        return unless fork

        indexed(fork) || File.join(home, "CLAUDE.local.#{fork}.md")
      end

      def home
        File.realpath(@input['cwd'])
      end

      def indexed(key)
        return if key.empty?

        entry = locals[/^- #{Regexp.escape(key)}: (.+)$/, 1]
        File.expand_path(entry.strip, home) if entry
      end

      def locals
        root = File.join(home, ROOT)
        File.exist?(root) ? File.read(root)[LOCALS, 1].to_s : ''
      end
    end
  end
end
