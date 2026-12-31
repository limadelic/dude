require 'json'
require 'open3'
require 'tempfile'

class MinionShell
  SESSION = 'sid-dune-sage'.freeze
  BACKGROUND = ' &'.freeze
  ROW = {
    'session_id' => SESSION,
    'agent_id' => 'a1',
    'hook_event_name' => 'PreToolUse',
    'permission_mode' => 'bypassPermissions'
  }.freeze

  def initialize(env, home:, dir:)
    @env = env
    @home = home
    @dir = dir
  end

  def run(command)
    answer = ask('Bash', bash_input(command))
    return [answer['permissionDecisionReason'], '', 0] if deny?(answer)
    return real(answer.dig('updatedInput', 'command')) if answer['updatedInput']

    real(command)
  end

  def deny?(answer) = answer['permissionDecision'] == 'deny'

  def ask(tool, input)
    out, errors, status = minion(tool, input)
    raise "dude minion failed:\n#{out}#{errors}" unless status.success?

    out.empty? ? {} : JSON.parse(out).fetch('hookSpecificOutput', {})
  end

  private

  def minion(tool, input)
    Open3.capture3(
      @env, 'zsh', '-lic', 'dude minion',
      chdir: @dir, stdin_data: hook(tool, input)
    )
  end

  def hook(tool, input)
    row = ROW.merge('tool_name' => tool, 'tool_input' => input)
    JSON.generate(row.merge('transcript_path' => transcript))
  end

  def transcript = File.join(@home, '.claude', 'jobs', "#{SESSION}.jsonl")

  def bash_input(command)
    background = command.end_with?(BACKGROUND)
    text = background ? command.delete_suffix(BACKGROUND) : command
    { 'command' => text, 'run_in_background' => background }
  end

  def real(command)
    Tempfile.create('minion') do |file|
      pid = Process.spawn(
        @env, 'zsh', '-lic', command,
        chdir: @dir, in: File::NULL, out: file, err: file, pgroup: true
      )
      status = Process.wait2(pid).last
      [File.read(file.path), '', status.exitstatus]
    end
  end
end
