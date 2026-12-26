require 'tmpdir'
require_relative 'yolo_shell'

module Dude
  module Launch
    class Yolo
      SKIP = '--dangerously-skip-permissions'
      RESUME = "claude #{SKIP} " \
               '-c "u have been restarted continue if needed"'

      def run
        unlock
        code = Dir.mktmpdir('dude') { |dir| start(File.join(dir, 'restart')) }
        exit code unless code.zero?
      end

      private

      def start(flag)
        @flag = flag
        agents
        resume while restart?
        @code
      end

      def unlock
        return if ENV['SSH_CONNECTION'].to_s.empty?
        return unless ENV['KEYCHAIN_UNLOCKED'].to_s.empty?

        system('security', 'unlock-keychain', keychain)
        ENV['KEYCHAIN_UNLOCKED'] = 'true'
      end

      def keychain
        File.expand_path('~/Library/Keychains/login.keychain-db')
      end

      def agents
        started = system(
          { 'DUDE_RESTART' => @flag },
          'claude', 'agents', SKIP
        )
        missing_claude if started.nil?
        @code = exit_code(started)
      end

      def missing_claude
        warn 'command not found: claude'
        exit 127
      end

      def exit_code(ok)
        return 0 if ok

        status = $?
        status.signaled? ? 128 + status.termsig : status.exitstatus
      end

      def restart?
        File.file?(@flag)
      end

      def resume
        File.delete(@flag)
        started = system(
          { 'DUDE_RESTART' => @flag },
          *YoloShell.new.argv(RESUME)
        )
        @code = exit_code(started)
      end
    end
  end
end
