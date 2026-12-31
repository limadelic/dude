require 'fileutils'
require 'json'

class ToolCall
  CALL = /\A([A-Z]\w*)\((.*)\)\z/
  FILES = %w[Read Edit Write].freeze
  AGENT_KEYS = { 'model' => 'model', 'type' => 'subagent_type' }.freeze
  ID = 'a'.freeze

  def self.call?(text) = CALL.match?(text)

  def initialize(shell)
    @shell = shell
  end

  def run(text)
    tool, arg = text.match(CALL).captures
    input = input(tool, arg)
    answer = @shell.ask(tool, input)
    return [answer['permissionDecisionReason'], '', 0] if @shell.deny?(answer)

    allow(tool, input)
  end

  private

  def allow(tool, input)
    log(tool, input) if @shell.minion?
    ['allowed', '', 0]
  end

  def log(tool, input)
    text = JSON.generate(row(tool, input)) + "\n"
    FileUtils.mkdir_p(File.dirname(@shell.log_path))
    File.write(@shell.log_path, text, mode: 'a')
  end

  def row(tool, input)
    {
      'timestamp' => Time.now.utc.strftime('%FT%T.%LZ'),
      'type' => 'assistant',
      'message' => { 'role' => 'assistant', 'content' => [block(tool, input)] }
    }
  end

  def block(tool, input)
    { 'type' => 'tool_use', 'id' => ID, 'name' => tool, 'input' => input }
  end

  def input(tool, arg)
    return { 'file_path' => @shell.path(arg) } if FILES.include?(tool)
    return agent_input(arg) if tool == 'Agent'
    return send_input(arg) if tool == 'SendMessage'
    return { 'command' => arg } if tool == 'Bash'

    loop_input(tool, arg)
  end

  def loop_input(tool, arg)
    return cron_input(arg) if tool == 'CronCreate'
    return { 'id' => arg } if tool == 'CronDelete'
    return { 'prompt' => arg } if tool == 'ScheduleWakeup'

    {}
  end

  def cron_input(arg)
    prompt, schedule = arg.split(', ', 2)
    { 'prompt' => prompt, 'schedule' => schedule }.compact
  end

  def agent_input(arg)
    prompt, *options = arg.split(', ')
    options.each_with_object({ 'prompt' => prompt }) do |option, input|
      input.merge!(agent_option(option))
    end
  end

  def agent_option(option)
    return { 'run_in_background' => false } if option == 'in the foreground'

    key, value = option.split(' ', 2)
    { AGENT_KEYS.fetch(key) => value }
  end

  def send_input(arg)
    to, message = arg.delete_prefix('to ').split(', ', 2)
    { 'to' => to, 'message' => message }.compact
  end
end
