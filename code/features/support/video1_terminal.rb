require 'pty'
require 'bundler'
require_relative 'gem_sandbox'
require_relative 'pty_run'

module Video1Terminal
  include PtyRun

  def video1_uninstall_on_terminal
    env = sandbox_env
    GemSandbox.check!(env, @root)
    output, status = video1_gem_uninstall(env)
    record_result(output.delete("\r"), '', status)
  end

  def video1_gem_uninstall(env)
    output = +''
    status = Bundler.with_unbundled_env do
      Dir.chdir(@root) { video1_spawn_uninstall(env, output) }
    end
    [output, status]
  end

  def video1_spawn_uninstall(env, output)
    reader, writer, pid = PTY.spawn(env, 'gem', 'uninstall', 'duder')
    in_time(output) { video1_answer_yes(reader, writer, output) }
    Process.wait2(pid).last
  end

  def video1_answer_yes(reader, writer, output)
    read_until(reader, output, '[Yn]')
    writer.print("y\n")
    video1_drain(reader, output)
  end

  def video1_drain(reader, output)
    drain(reader, output)
  rescue EOFError, Errno::EIO
    nil
  end
end
