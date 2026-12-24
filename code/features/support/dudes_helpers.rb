module DudesHelpers
  def stub_backticks(mocks)
    allow_any_instance_of(Object).to receive(:`) do |_receiver, cmd|
      match = mocks.find { |pattern, _| pattern_matches?(pattern, cmd) }
      match ? match[1] : ''
    end
  end

  def pattern_matches?(pattern, cmd)
    pattern.split.all? { |word| cmd.include?(word) }
  end

  def capture_stdout
    original = $stdout
    $stdout = StringIO.new
    yield
    ensure_stdout_restored(original)
  end

  def ensure_stdout_restored(original)
    $stdout.string.chomp
  ensure
    $stdout = original
  end

  def verify_table(table)
    table.raw.flatten.each { |row| verify_row(row.strip) }
  end

  def verify_row(row)
    is_negative = row.start_with?('(') && row.end_with?(')')
    is_negative ? verify_mocks_exclude(row[1..-2]) : verify_mocks_match(row)
  end

  def verify_mocks_match(expected)
    msg = "Expected '#{expected}' in output:\n#{@output}"
    raise msg unless @output.include?(expected)
  end

  def verify_mocks_exclude(val)
    msg = "Not expected '#{val}' in output:\n#{@output}"
    raise msg if @output.include?(val)
  end

  def verify_shell_output(cmd, expected, output)
    msg = "Expected '#{expected}' in output of '#{cmd}':\n#{output}"
    raise msg unless output.include?(expected)
  end
end
