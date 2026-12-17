require_relative 'session'

module Dude
  module Local
    class Resolver
      FORK = / ⑂ (.+)\z/
      ROOT = 'CLAUDE.local.md'
      LOCALS = /^# Locals\n(.*?)(?=^#+(\s|$)|\z)/m

      def self.silo(name)
        name.sub(FORK, '').split('.').last.to_s
      end

      def initialize(input, claude)
        @input = input
        @claude = claude
      end

      def path
        indexed(name) || fork_local || idol_local || File.join(home, ROOT)
      end

      private

      def name
        Session.new(@input['session_id'], @claude).name.to_s
      end

      def fork
        name[FORK, 1]
      end

      def base
        name.sub(FORK, '')
      end

      def idol_home
        File.join(home, '.claude', 'silos', self.class.silo(name))
      end

      def fork_local
        return unless fork
        return File.join(idol_home, local_name(fork)) if base.include?('.')

        indexed(fork) || File.join(home, local_name(fork))
      end

      def local_name(fork)
        "CLAUDE.local.#{fork}.md"
      end

      def idol_local
        return if fork || base.empty?

        file = File.join(idol_home, ROOT)
        file if File.exist?(file)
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
