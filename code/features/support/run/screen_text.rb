require 'fileutils'
require 'open3'
require_relative 'constants'
require_relative 'gem_sandbox'
require_relative '../cover'
require_relative '../guards/open_check'
require_relative '../guards/path/guard'

module ScreenText
  NAMES = Spec::OpenCheck::NAMES
  ANSI = DudeGrammar::Constants::ANSI
  OpenCheck = Spec::OpenCheck
  Guard = Spec::Path::Guard

  def self.gem_path
    @gem_path ||= GemSandbox.answers({}).to_h['GEM_PATH'].to_s
  end

  def capture(*command, input: '', home: @home, pomo: pomo_env)
    env = guarded_env(home, pomo)
    options = { chdir: @folder || lane(home:), stdin_data: input }
    @screen, errors, status = Open3.capture3(env, *command, **options)
    @output = @screen + errors
    @status = status.exitstatus
  end

  def guarded_env(home, pomo)
    env = command_env(home:, pomo:)
    OpenCheck.run(openers, env, %w[-lic], guarded)
    env
  end

  def openers
    [Guard.dir]
  end

  def guarded
    NAMES
  end

  def command_env(home: @home, pomo: pomo_env)
    vars = {
      'HOME' => home,
      'CLAUDE_CODE_SESSION_ID' => @session_id,
      'GEM_PATH' => ScreenText.gem_path,
      'DUDE_SCRATCH' => File.join(home, 'scratch'),
      'skip_global_compinit' => '1'
    }
    unbundled.merge(vars).merge(pomo).merge(Cover.env)
  end

  def unbundled = ENV.keys.grep(/\A(BUNDLE|RUBY)/).to_h { [_1, nil] }

  def lane(home: @home)
    File.join(home, 'lane').tap { FileUtils.mkdir_p(_1) }
  end

  def screen_text(text)
    wanted = text.gsub('$HOME', File.realpath(@home)).lines.map(&:rstrip)
    found = @screen.gsub(ANSI, '').lines.map(&:rstrip)
    raise "Expected:\n#{text}\ngot:\n#{@screen}" unless found == wanted
  end
end
