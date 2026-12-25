require 'pty'
require 'bundler'
require_relative 'gem_sandbox'
require_relative 'pty_run'

module RoundTripTerminal
  include PtyRun

  def trip_uninstall_on_terminal
    env = sandbox_env
    GemSandbox.check!(env, @root)
    output, status = trip_gem_uninstall(env)
    record_result(output.delete("\r"), '', status)
  end

  def trip_gem_uninstall(env)
    output = +''
    status = Bundler.with_unbundled_env do
      Dir.chdir(@root) { trip_spawn_uninstall(env, output) }
    end
    [output, status]
  end

  def trip_spawn_uninstall(env, output)
    reader, writer, pid = PTY.spawn(env, 'gem', 'uninstall', 'duder')
    in_time(output) { trip_answer_yes(reader, writer, output) }
    Process.wait2(pid).last
  end

  def trip_answer_yes(reader, writer, output)
    read_until(reader, output, '[Yn]')
    writer.print("y\n")
    trip_drain(reader, output)
  end

  def trip_drain(reader, output)
    drain(reader, output)
  rescue EOFError, Errno::EIO
    nil
  end
end
