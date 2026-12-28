require_relative 'files'

module Dude
  module Shell
    def self.folder?(path) = Files.directory?(path)

    def self.capture2(*argv, chdir: '.')
      pipe(argv, chdir, nil)
    end

    def self.capture2e(*argv, chdir: '.')
      pipe(argv, chdir, [:child, :out])
    end

    def self.capture3(*argv, chdir: '.')
      Files.tempfile('claude') do |err|
        out, status = pipe(argv, chdir, err)
        err.rewind
        [out, err.read, status]
      end
    end

    def self.pipe(argv, chdir, err)
      io = IO.popen(command(argv), 'r', **options(chdir, err))
      [drain(io), Process.last_status]
    end

    def self.run(*argv, chdir: '.')
      Kernel.system(*argv, chdir: chdir)
    end

    def self.launch(...) = Process.spawn(...)

    def self.wait(pid) = Process.wait2(pid).last

    def self.kill(signal, pid) = Process.kill(signal, pid)

    def self.command(argv)
      argv.first.is_a?(Hash) ? argv : [{}, *argv]
    end

    def self.drain(io)
      io.read
    ensure
      io.close
    end

    def self.options(chdir, err)
      { chdir: chdir, in: File::NULL, **(err ? { err: err } : {}) }
    end

    private

    def capture2(...) = Shell.capture2(...)
    def capture3(...) = Shell.capture3(...)
    def capture2e(...) = Shell.capture2e(...)
    def run(...) = Shell.run(...)
    def launch(...) = Shell.launch(...)
  end
end
