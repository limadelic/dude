require 'tmpdir'

module Dude
  class Yolo
    def run
      unlock
      Dir.mktmpdir('dude') { |dir| start(File.join(dir, 'restart')) }
    end

    private

    def start(flag)
      @flag = flag
      agents
      resume while restart?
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
        'claude', 'agents', '--dangerously-skip-permissions'
      )
      missing_claude if started.nil?
    end

    def missing_claude
      warn 'command not found: claude'
      exit 127
    end

    def restart?
      File.file?(@flag)
    end

    def resume
      File.delete(@flag)
      system(
        { 'DUDE_RESTART' => @flag },
        'zsh', '-c',
        'source ~/.zshrc; claude --dangerously-skip-permissions ' \
        '-c "u have been restarted continue if needed"'
      )
    end
  end
end
