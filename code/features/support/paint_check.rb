module PaintCheck
  PAINTS = {
    'red' => '48;2;255;110;110', 'green' => '42',
    'yellow' => '48;2;255;215;0', 'blue' => '48;2;95;175;255',
    'purple' => '45', 'cyan' => '46', 'orange' => '48;5;208',
    'pink' => '48;5;205'
  }

  def paint?(second)
    second == 'default' || PAINTS.key?(second)
  end

  def paint_check(name, color)
    lines = @output.lines.select { |line| named?(line, name) }
    raise "Expected '#{name}' in:\n#{plain}" if lines.empty?
    return if paint_ok?(lines, color)

    raise "Expected '#{name}' #{color} in:\n#{plain}"
  end

  def paint_ok?(lines, color)
    return lines.none? { |line| painted?(line) } if color == 'default'

    lines.any? { |line| line.include?("\e[30;#{PAINTS.fetch(color)}m") }
  end

  def painted?(line)
    PAINTS.values.any? { |code| line.include?("\e[30;#{code}m") }
  end

  def named?(line, name)
    text = line.gsub(DudeGrammar::ANSI, '').strip
    return true if text == name

    text.start_with?("#{name} ") && !text.start_with?("#{name} ⑂")
  end
end
