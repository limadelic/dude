require_relative 'files'
require_relative 'terminal'

module Dude
  def self.shell = Shell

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
        [out, err.read, status] if status
      end
    end

    def self.pipe(argv, chdir, err)
      io = IO.popen(command(argv), 'r', **options(chdir, err))
      [drain(io), Process.last_status]
    rescue Errno::ENOENT
      nil
    end

    def self.run(*argv, chdir: '.')
      Kernel.system(*argv, chdir: chdir)
    end

    def self.launch(...) = Process.spawn(...)

    def self.launch_quiet(*argv, **options)
      launch(*argv, in: File::NULL, out: File::NULL, err: File::NULL, **options)
    end

    def self.wait(pid) = Process.wait2(pid).last

    def self.kill(signal, pid) = Process.kill(signal, pid)

    def self.pid = Process.pid

    def self.group = Process.getpgrp

    def self.detach(pid) = Process.detach(pid)

    def self.trap(...) = Signal.trap(...)

    def self.stop(pid)
      Process.kill('TERM', pid)
    rescue Errno::ESRCH
      nil
    end

    def self.background(name, &work)
      reader, writer = IO.pipe
      detach(Process.fork { child(name, writer, &work) })
      writer.close
      reader.read
    end

    def self.child(name, writer, &work)
      daemonize(name)
      work.call(-> { writer.close })
    ensure
      Terminal.exit!(0)
    end

    def self.daemonize(name)
      Process.setsid
      $0 = name
      Terminal.silence
    end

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
