require_relative '../env'
require_relative '../shell'
require_relative '../terminal'
require_relative 'exit_code'
require_relative 'yolo_shell'
require_relative '../files'

module Dude
  module Launch
    class Yolo
      SKIP = '--dangerously-skip-permissions'
      RESUME = "claude #{SKIP} " \
               '-c "u have been restarted continue if needed"'

      def initialize(env: Env, files: Files, sh: Shell)
        @env = env
        @files = files
        @sh = sh
        @shell = YoloShell.new(env)
      end

      def run
        unlock
        code = @files.mktmpdir('dude') do |dir|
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
        return if @env['SSH_CONNECTION'].to_s.empty?
        return unless @env['KEYCHAIN_UNLOCKED'].to_s.empty?

        @sh.run('security', 'unlock-keychain', keychain)
        @env['KEYCHAIN_UNLOCKED'] = 'true'
      end

      def keychain
        File.join(Env.home, 'Library/Keychains/login.keychain-db')
      end

      def agents
        started = @sh.run(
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
        @files.file?(@flag)
      end

      def resume
        @files.delete(@flag)
        started = @sh.run(
          { 'DUDE_RESTART' => @flag },
          *@shell.argv(RESUME)
        )
        @code = exit_code(started)
      end
    end
  end
end
