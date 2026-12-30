require 'io/wait'

module Dude
  module Terminal
    include File::Constants

    def self.puts(...) = Kernel.puts(...)
    def self.print(...) = Kernel.print(...)
    def self.warn(...) = Kernel.warn(...)
    def self.abort(...) = Kernel.abort(...)
    def self.exit(...) = Kernel.exit(...)
    def self.exit!(...) = Kernel.exit!(...)
    def self.flush = $stdout.flush
    def self.input = $stdin
    def self.output = $stdout
    def self.args = ARGV

    def self.read
      return '' if input.tty?
      return '' unless input.wait_readable(1)

      input.read
    end

    def self.width
      require 'thor/shell/terminal'
      Thor::Shell::Terminal.terminal_width if $stdout.tty?
    end

    def self.swap(out, err = $stderr)
      saved = [$stdout, $stderr]
      $stdout, $stderr = out, err
      yield
    ensure
      $stdout, $stderr = saved
    end

    def self.silence
      STDIN.reopen(NULL)
      STDOUT.reopen(NULL, 'w')
      STDERR.reopen(NULL, 'w')
    end
  end
end
