require 'open3'

module ScreenText
  def capture(*command)
    @screen, errors, status = Open3.capture3(
      { 'HOME' => @home, 'CLAUDE_CODE_SESSION_ID' => @session_id },
      *command, chdir: @folder || Dir.pwd
    )
    @output = @screen + errors
    @status = status.exitstatus
  end

  def screen_text(text)
    wanted = text.gsub('$HOME', File.realpath(@home)).lines.map(&:rstrip)
    found = @screen.gsub(DudeGrammar::ANSI, '').lines.map(&:rstrip)
    raise "Expected:\n#{text}\ngot:\n#{@screen}" unless found == wanted
  end
end
