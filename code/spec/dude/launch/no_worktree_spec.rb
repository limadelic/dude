require_relative '../../spec_helper'
require_relative '../../../lib/dude/launch/no_worktree'

describe Dude::Launch::NoWorktree do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:reason) do
    "Worktrees are not allowed. Run the agent without isolation, " \
      "in the dom folder on its branch.\n"
  end

  def warned = output(reason).to_stderr

  context 'when the agent asks for a worktree' do
    before { mock($stdin).read { '{"tool_input":{"isolation":"worktree"}}' } }

    it 'warns the reason and exits' do
      expect { sut.run }.to raise_error(SystemExit).and output(reason).to_stderr
    end

    it 'exits with status 2' do
      expect { sut.run }.to raise_error(having_attributes(status: 2)).and warned
    end
  end

  context 'when the agent asks for no worktree' do
    {
      'a remote isolation' => '{"tool_input":{"isolation":"remote"}}',
      'no isolation' => '{"tool_input":{}}',
      'no tool input' => '{}',
      'only a tool name' => '{"tool_name":"Agent"}',
      'a string tool input' => '{"tool_input":"worktree"}',
      'an empty array' => '[]',
      'null' => 'null',
      'broken JSON' => 'not json',
      'empty input' => ''
    }.each do |kase, text|
      context "with #{kase}" do
        before { mock($stdin).read { text } }

        it "lets the agent go on with #{kase}" do
          expect { sut.run }.to output('').to_stderr
        end
      end
    end
  end
end
