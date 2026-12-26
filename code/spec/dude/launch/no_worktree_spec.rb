require_relative '../../spec_helper'
require_relative '../../../lib/dude/launch/no_worktree'

describe Dude::Launch::NoWorktree do
  include RR::DSL

  def run(text)
    stub($stdin).read { text }
    described_class.new.run
  rescue SystemExit => e
    e.status
  end

  it 'stops an agent with a worktree' do
    text = '{"tool_input":{"isolation":"worktree"}}'
    status = nil
    expect { status = run(text) }
      .to output("#{described_class::REASON}\n").to_stderr
    expect(status).to eq 2
  end

  [
    '{"tool_input":{"isolation":"remote"}}', '{"tool_input":{}}', '{}',
    '{"tool_name":"Agent"}', '{"tool_input":"worktree"}', '[]', 'null',
    'not json', ''
  ].each do |text|
    it "lets #{text.inspect} go on with no word" do
      status = :none
      expect { status = run(text) }.not_to output.to_stderr
      expect(status).to be_nil
    end
  end
end
