require_relative 'constants'

module PaintCheck
  ANSI = DudeGrammar::Constants::ANSI

  def named?(line, name)
    text = line.gsub(ANSI, '').strip
    return true if text == name

    text.start_with?("#{name} ") && !text.start_with?("#{name} ⑂")
  end
end
