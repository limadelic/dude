require_relative '../env'
require_relative '../shell'
require_relative '../terminal'
require_relative 'exit_code'
require_relative 'yolo_shell'
require_relative '../files'

module Dude
  module Launch
    def self.yolo(...) = Yolo.new(...)

    class Yolo
      SKIP = '--dangerously-skip-permissions'
      RESUME = "claude #{SKIP} " \
               '-c "u have been restarted continue if needed"'

      def initialize
        @shell = YoloShell.new
      end

      def run
        unlock
        code = Files.mktmpdir('dude') do |dir|
          start(File.join(dir, 'restart'))
        end
        Terminal.exit code unless code.zero?
      end

      private

      def start(flag)
        @flag = flag
        agents
        resume while restart?
        @code
      end

      def unlock
        return if Env['SSH_CONNECTION'].to_s.empty?
        return unless Env['KEYCHAIN_UNLOCKED'].to_s.empty?

        Shell.run('security', 'unlock-keychain', keychain)
        Env['KEYCHAIN_UNLOCKED'] = 'true'
      end

      def keychain
        File.join(Env.home, 'Library/Keychains/login.keychain-db')
      end

      def agents
        started = Shell.run(
          { 'DUDE_RESTART' => @flag },
          'claude', 'agents', SKIP
        )
        no_claude if started.nil?
        @code = exit_code(started)
      end

      def no_claude
        Terminal.warn 'command not found: claude'
        Terminal.exit 127
      end

      def exit_code(ok)
        ok ? 0 : ExitCode.of($?)
      end

      def restart?
        Files.file?(@flag)
      end

      def resume
        Files.delete(@flag)
        started = Shell.run(
          { 'DUDE_RESTART' => @flag },
          *@shell.argv(RESUME)
        )
        @code = exit_code(started)
      end
    end
  end
end
