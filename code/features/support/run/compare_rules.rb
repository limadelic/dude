require_relative 'constants'

module CompareRules
  ANSI = DudeGrammar::Constants::ANSI
  SGR = /\e\[([\d;]*)m/
  STRUCK_MARK = /\A(\s*)~(?!\/|\s*\z)/
  COLOR_ARGS = { '5' => 2, '2' => 4 }.freeze

  def struck_line?(line)
    line.scan(SGR).any? { |(codes)| struck_codes?(codes.split(';')) }
  end

  def struck_codes?(codes)
    code, *rest = codes
    return false if code.nil?
    return true if code == '9'
    return struck_codes?(skip_color(rest)) if %w[38 48].include?(code)

    struck_codes?(rest)
  end

  def skip_color(rest)
    rest.drop(COLOR_ARGS.fetch(rest.first, 0))
  end

  def struck_row?(text)
    text.start_with?('~') && !text.start_with?('~/')
  end

  def home_text(text)
    text.gsub('$HOME', '~').gsub(File.realpath(@home), '~')
  end

  def doc_rows(text)
    text.lines.map do |line|
      [home_text(line.sub(STRUCK_MARK, '\1')).rstrip, line.match?(STRUCK_MARK)]
    end
  end

  def screen_rows
    @output.lines.map do |line|
      [home_text(line.gsub(ANSI, '')).rstrip, struck_line?(line)]
    end
  end

  def trim_rows(rows)
    rows.reverse.drop_while { |text, struck| text.empty? && !struck }.reverse
  end

  def rows_text(rows)
    rows.map do |text, struck|
      struck ? text.sub(/\A(\s*)/, '\1~') : text
    end.join("\n")
  end
end
