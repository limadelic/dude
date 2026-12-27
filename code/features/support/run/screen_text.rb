require 'fileutils'
require 'open3'
require_relative 'gem_sandbox'

module ScreenText
  def self.gem_path
    @gem_path ||= GemSandbox.answers({}).to_h['GEM_PATH'].to_s
  end

  def capture(*command, input: '')
    Spec::OpenCheck.run(openers, command_env, %w[-lic], guarded)
    options = { chdir: @folder || lane, stdin_data: input }
    @screen, errors, status = Open3.capture3(command_env, *command, **options)
    @output = @screen + errors
    @status = status.exitstatus
  end

  def openers
    [Spec::Path::Guard.dir]
  end

  def guarded
    Spec::OpenCheck::NAMES
  end

  def command_env
    vars = {
      'HOME' => @home,
      'CLAUDE_CODE_SESSION_ID' => @session_id,
      'GEM_PATH' => ScreenText.gem_path,
      'skip_global_compinit' => '1'
    }
    unbundled.merge(vars).merge(pomo_env)
  end

  def unbundled = ENV.keys.grep(/\A(BUNDLE|RUBY)/).to_h { [_1, nil] }

  def lane
    File.join(@home, 'lane').tap { FileUtils.mkdir_p(_1) }
  end

  def screen_text(text)
    wanted = text.gsub('$HOME', File.realpath(@home)).lines.map(&:rstrip)
    found = @screen.gsub(DudeGrammar::ANSI, '').lines.map(&:rstrip)
    raise "Expected:\n#{text}\ngot:\n#{@screen}" unless found == wanted
  end
end
