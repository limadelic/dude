module CommandRun
  def run_command(command)
    raise 'no @roster tag: refusing to run on the real home' unless @home

    Timeout.timeout(@time_limit) { run_shell(command) }
  end

  def run_shell(command)
    return change_folder(command.delete_prefix('cd ')) if cd?(command)

    capture('zsh', '-lic', command, input: @hook_input)
    wait_disk
  end

  def cd?(command) = command.start_with?('cd ')

  def change_folder(dir)
    capture('zsh', '-lic', "cd #{dir} && pwd")
    raise "cd #{dir} failed:\n#{@output}" unless @status.zero?

    @folder = @screen.strip
  end

  def rows_check(arg)
    return docstring_check(arg) unless arg.is_a?(Cucumber::MultilineArgument::DataTable)

    line_rows_check(arg)
  end

  def line_rows_check(table)
    table.raw.each do |row|
      raise "Expected one column, got #{row.inspect}" unless row.size == 1

      row_text_check(row.first.strip.gsub('$HOME', File.realpath(@home)))
    end
  end

  def row_text_check(text)
    return struck_check(text.delete_prefix('~')) if struck_row?(text)

    line_check_text(text)
  end

  def line_check_text(text)
    wanted = home_text(text)
    found = home_text(plain).lines.any? { |line| line.include?(wanted) }
    raise "Expected a line with '#{text}' in:\n#{plain}" unless found
  end

  def docstring_check(text)
    wanted = trim_rows(docstring_rows(text.to_s))
    found = trim_rows(screen_rows)
    return if wanted == found

    raise "Expected:\n#{rows_text(wanted)}\ngot:\n#{rows_text(found)}"
  end
end
