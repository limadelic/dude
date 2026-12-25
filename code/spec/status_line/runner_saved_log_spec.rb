require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/runner'

describe Dude::StatusLine::Runner do
  include RR::DSL

  it 'starts the context from the log state saved for the session' do
    input = { 'session_id' => 'sid', 'context_window' => {} }.to_json
    stub(Dude::StatusLine::BarSnapshot).read('sid') do
      { 'log' => { 'tokens' => 65_130 } }
    end

    context = described_class.new(input, window: '200000').send(:context)

    expect(context.state).to eq('tokens' => 65_130)
  end

  it 'starts from the saved log state and reads no status file' do
    input = { 'session_id' => 'sid', 'context_window' => {} }.to_json
    dont_allow(Dude::StatusLine::StatusFile).load
    stub(Dude::StatusLine::BarSnapshot).read('sid') do
      { 'log' => { 'tokens' => 65_130 } }
    end

    context = described_class.new(input, window: '200000').send(:context)

    expect(context.state).to eq('tokens' => 65_130)
  end
end
