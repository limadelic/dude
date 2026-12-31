class ToolCall
  CALL = /\A([A-Z]\w*)\((.*)\)\z/

  def self.call?(text) = CALL.match?(text)

  def initialize(shell)
    @shell = shell
  end

  def run(text)
    tool, arg = text.match(CALL).captures
    answer = @shell.ask(tool, input(tool, arg))
    return [answer['permissionDecisionReason'], '', 0] if @shell.deny?(answer)

    ['allowed', '', 0]
  end

  private

  def input(tool, arg)
    case tool
    when 'Read' then { 'file_path' => arg }
    when 'SendMessage' then { 'to' => arg.delete_prefix('to ') }
    else {}
    end
  end
end
