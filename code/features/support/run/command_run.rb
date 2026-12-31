require_relative 'minion_shell'

module CommandRun
  AGENT = MinionShell::AGENT
  SESSION = MinionShell::SESSION
  DataTable = Cucumber::MultilineArgument::DataTable

  def run_command(command)
    raise 'no @roster tag: refusing to run on the real home' unless @home

    Timeout.timeout(@time_limit) { run_shell(command) }
  end

  def run_shell(command)
    return go_to(command.delete_prefix('cd ')) if cd?(command)
    return minion_shell(command) if @minion || ToolCall.call?(command)

    capture('zsh', '-lic', command, input: @hook_input)
  end

  def minion_shell(command)
    env = guarded_env(@home, pomo_env)
    shell = MinionShell.new(env, home: File.realpath(@home), dir: where, **who)
    out, errors, @status = minion_run(shell, command)
    @screen = out
    @output = out + errors
  end

  def minion_run(shell, command)
    return ToolCall.new(shell).run(command) if ToolCall.call?(command)

    shell.run(command)
  end

  def where = @folder || lane

  def who
    agent = AGENT if @minion
    { session: @session_id || SESSION, agent: agent }
  end

  def cd?(command) = command.start_with?('cd ')

  def go_to(dir)
    capture('zsh', '-lic', "cd #{dir} && pwd")
    raise "cd #{dir} failed:\n#{@output}" unless @status.zero?

    @folder = @screen.strip
  end

  def rows_check(arg)
    return doc_check(arg) unless arg.is_a?(DataTable)

    table_check(arg)
  end

  def table_check(table)
    table.raw.each do |row|
      raise "Expected one column, got #{row.inspect}" unless row.size == 1

      row_check(row.first.strip.gsub('$HOME', File.realpath(@home)))
    end
  end

  def row_check(text)
    return struck_check(text.delete_prefix('~')) if struck_row?(text)

    line_check(text)
  end

  def line_check(text)
    wanted = home_text(text)
    found = home_text(plain).lines.any? { |line| line.include?(wanted) }
    raise "Expected a line with '#{text}' in:\n#{plain}" unless found
  end

  def doc_check(text)
    wanted = trim_rows(doc_rows(text.to_s))
    found = trim_rows(screen_rows)
    return if wanted == found

    raise "Expected:\n#{rows_text(wanted)}\ngot:\n#{rows_text(found)}"
  end
end
