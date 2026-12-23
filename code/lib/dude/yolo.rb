module Dude
  class Yolo
    def run(*args)
      restart? ? resume : agents(*args)
      resume while restart?
    end

    private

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
