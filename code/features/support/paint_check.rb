module PaintCheck
  def named?(line, name)
    text = line.gsub(DudeGrammar::ANSI, '').strip
    return true if text == name

    text.start_with?("#{name} ") && !text.start_with?("#{name} ⑂")
  end
end
