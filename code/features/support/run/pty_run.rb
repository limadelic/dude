require 'pty'
require 'shellwords'
require 'timeout'
require_relative '../guards/open_check'
require_relative '../guards/path/guard'

module PtyRun
  Expired = Timeout::Error
  EIO = Errno::EIO
  OpenCheck = Spec::OpenCheck
  Guard = Spec::Path::Guard
  REPLIES = { 'yes' => "y\n", 'no' => "n\n", 'ctrl-c' => "\x03" }.freeze
  PROMPT = 'Trust this folder?'.freeze

  def pty_run(args, answer)
    raise 'no @roster tag: refusing to run on the real home' unless @home

    OpenCheck.run([Guard.dir], { 'HOME' => @home }, %w[-dlic])
    output = +''
    @status = in_time(output) { pty_spawn(args, answer, output) }.exitstatus
    @screen = @output = output.delete("\r")
  end

  def in_time(output, &)
    Timeout.timeout(120, &)
  rescue Expired
    raise "No answer from the terminal, its screen: #{output.inspect}"
  end

  def pty_spawn(args, answer, output)
    command = "cd #{Shellwords.escape(@folder || lane)} && dude #{args}"
    env = command_env(home: @home)
    reader, writer, pid = PTY.spawn(env, 'zsh', '-dlic', command)
    pty_read(reader, writer, output, REPLIES[answer].to_s)
    Process.wait2(pid).last
  end

  def pty_read(reader, writer, output, reply)
    read_until(reader, output, PROMPT)
    writer.print(reply)
    drain(reader, output)
  rescue EOFError, EIO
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
