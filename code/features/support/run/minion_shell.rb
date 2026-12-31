require 'json'
require 'open3'
require 'tempfile'

class MinionShell
  SESSION = 'sid-dune-sage'.freeze
  AGENT = 'a1'.freeze
  BACKGROUND = ' &'.freeze
  ROW = {
    'hook_event_name' => 'PreToolUse',
    'permission_mode' => 'bypassPermissions'
  }.freeze

  def initialize(env, home:, dir:, session: SESSION, agent: nil)
    @env = env
    @home = home
    @dir = dir
    @session = session
    @agent = agent
  end

  def run(command)
    answer = ask('Bash', bash_input(command))
    return [answer['permissionDecisionReason'], '', 0] if deny?(answer)
    return real(answer.dig('updatedInput', 'command')) if answer['updatedInput']

    real(command)
  end

  def deny?(answer) = answer['permissionDecision'] == 'deny'

  def minion? = !@agent.nil?

  def path(text) = text.sub(/\A~/, @home)

  def log_path = File.join(jobs, @session, 'subagents', "agent-#{@agent}.jsonl")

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
    row = ROW.merge('session_id' => @session, 'tool_name' => tool)
    row.merge!('tool_input' => input, 'transcript_path' => transcript)
    row['cwd'] = @dir
    row['agent_id'] = @agent if @agent
    JSON.generate(row)
  end

  def jobs = File.join(@home, '.claude', 'jobs')

  def transcript = File.join(jobs, "#{@session}.jsonl")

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
