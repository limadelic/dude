require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/minion'

module Dude
  describe Minion::Bash::Shell do
    let(:tool) { 'Bash' }
    let(:input) { { 'command' => 'ls', 'run_in_background' => true } }
    let(:data) { { 'tool_name' => tool, 'tool_input' => input } }
    let(:reason) { described_class.new(data).reason }
    let(:ask) do
      'no shell in the background for a minion: ' \
        'run it in the foreground, or report'
    end

    it('refuses a Bash in the background') { expect(reason).to eq ask }

    context 'when it is in the foreground' do
      let(:input) { { 'command' => 'ls', 'run_in_background' => false } }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with no background field' do
      let(:input) { { 'command' => 'ls' } }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with an Edit in the background' do
      let(:tool) { 'Edit' }

      it('is silent') { expect(reason).to be_nil }
    end

    def reason_of(command)
      input = { 'command' => command, 'run_in_background' => false }
      described_class.new('tool_name' => tool, 'tool_input' => input).reason
    end

    [
      'ls &', 'ls & ', 'sleep 5 & echo x', '(ls &)', "ls # x\nls &",
      "bash <<EOF\nls &\nEOF", 'echo "$(ls &)"', 'echo "$(ls "$D" &)"',
      "/bin/bash <<EOF\nls &\nEOF", "cat <<EOF | sh\nls &\nEOF",
      "bash -c \"$(cat <<'EOF'\nls &\nEOF\n)\""
    ].each do |command|
      it("refuses #{command.inspect}") { expect(reason_of(command)).to eq ask }
    end

    [
      'ls && pwd', 'ls 2>&1', 'ls &> /tmp/x', 'echo "a & b"', "echo 'a &'",
      'echo a \& b', 'curl "http://x/?a=1&b=2"', 'exec 3<&0', 'ls |& cat',
      'ls # a & b', "cat > /tmp/x <<EOF\nQ & A\nEOF",
      "gh pr create --body-file - <<'EOF'\nQ & A\nEOF",
      "git commit -F - <<'EOF'\nls &\nEOF",
      'git commit -m "Use \`x\` & y"', 'git commit -m "a & b $(cat t)"'
    ].each do |command|
      it("is silent for #{command}") { expect(reason_of(command)).to be_nil }
    end
  end
end
