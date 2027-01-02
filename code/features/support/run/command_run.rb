module CommandRun
  DataTable = Cucumber::MultilineArgument::DataTable

  def run_command(command)
    raise 'no @roster tag: refusing to run on the real home' unless @home

    Timeout.timeout(@time_limit) { run_shell(command) }
  end

  def run_shell(command)
    File.write(folder_file, '')
    capture(kept(command), input: '')
    folder = File.read(folder_file).strip
    @folder = folder unless folder.empty?
  end

  def kept(command) = "#{command}\nlast=$?\npwd > #{folder_file}\nexit $last"

  def folder_file
    @folder_file ||= File.join(Dir.mktmpdir('cukefolder'), 'folder')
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
    wanted = home_text(text, @home)
    found = home_text(plain, @home).lines.any? { |line| line.include?(wanted) }
    raise "Expected a line with '#{text}' in:\n#{plain}" unless found
  end

  def doc_check(text)
    return if same_rows?(text.to_s, @output, @home)

    wanted = doc_rows(text.to_s, @home)
    printed = printed_rows(@output, @home)
    raise "Expected:\n#{rows_text(wanted)}\ngot:\n#{rows_text(printed)}"
  end
end
