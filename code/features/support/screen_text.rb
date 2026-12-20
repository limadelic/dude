module ScreenText
  def screen_text(text)
    wanted = text.lines.map(&:rstrip)
    found = plain.lines.map(&:rstrip)
    found.reject! { |line| line.match?(/: warning: /) }
    raise "Expected:\n#{text}\ngot:\n#{plain}" unless found == wanted
  end
end
