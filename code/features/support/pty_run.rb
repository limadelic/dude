require 'pty'
require 'shellwords'
require 'timeout'

module PtyRun
  REPLIES = { 'yes' => "y\n", 'no' => "n\n", 'ctrl-c' => "\x03" }.freeze
  PROMPT = 'Trust this folder?'.freeze

  def pty_run(args, answer)
    raise 'no @roster tag: refusing to run on the real home' unless @home

    output = +''
    status = Timeout.timeout(120) { pty_spawn(args, answer, output) }
    @screen = @output = output.delete("\r")
    @status = status.exitstatus
  end

  def pty_spawn(args, answer, output)
    command = "cd #{Shellwords.escape(@folder || Dir.pwd)} && dude #{args}"
    env = { 'HOME' => @home, 'CLAUDE_CODE_SESSION_ID' => @session_id }
    reader, writer, pid = PTY.spawn(env, 'zsh', '-lic', command)
    pty_read(reader, writer, output, REPLIES[answer].to_s)
    Process.wait2(pid).last
  end

  def pty_read(reader, writer, output, reply)
    read_until(reader, output, PROMPT)
    writer.print(reply)
    drain(reader, output)
  rescue EOFError, Errno::EIO
    nil
  end

  def read_until(reader, output, text)
    output << chunk(reader) until output.include?(text)
  end

  def drain(reader, output)
    loop { output << chunk(reader) }
  end

  def chunk(reader) = reader.readpartial(4096).force_encoding('UTF-8')
end
