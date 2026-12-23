module Dude
  class Yolo
    def run(*args)
      unlock
      restart? ? resume : agents(*args)
      resume while restart?
    end

    private

    def unlock
      return if ENV['SSH_CONNECTION'].to_s.empty?
      return unless ENV['KEYCHAIN_UNLOCKED'].to_s.empty?

      system('security', 'unlock-keychain', keychain)
      ENV['KEYCHAIN_UNLOCKED'] = 'true'
    end

    def keychain
      File.expand_path('~/Library/Keychains/login.keychain-db')
    end

    def agents(*args)
      system('claude', 'agents', '--dangerously-skip-permissions', *args)
    end

    def restart?
      File.file?('restart')
    end

    def resume
      File.delete('restart')
      system(
        'zsh', '-c',
        'source ~/.zshrc; claude --dangerously-skip-permissions ' \
        '-c "u have been restarted continue if needed"'
      )
    end
  end
end
