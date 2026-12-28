require 'shellwords'
require_relative '../dude/shell'
require_relative '../dude/terminal'

class Ship
  class Shell
    LINK = %w[
      -o ConnectTimeout=10 -o ServerAliveInterval=5 -o ServerAliveCountMax=3
    ]

    def initialize(host, shell: Dude::Shell)
      @host = host
      @shell = shell
    end

    def run(step, *command, **options)
      check(step, @shell.capture2e(*command, **options))
    end

    def there(step, command) = check(step, ssh(command))

    def copy(gem) = run('scp', 'scp', '-q', *LINK, gem, "#{@host}:/tmp/")

    def answers? = ssh('true').last.success?

    private

    def ssh(command)
      line = "zsh -lic #{Shellwords.escape(command)}"
      @shell.capture2e('ssh', '-n', *LINK, @host, line)
    end

    def check(step, result)
      output, status = result
      return output if status.success?

      Dude::Terminal.abort "#{step} failed, exit #{status.exitstatus}\n" \
        "#{output}"
    end
  end
end
