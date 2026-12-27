require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/claude'

describe Dude::Dudes::Claude do
  include RR::DSL

  let(:child) { Dude::Launch::Child }
  let(:ask) { described_class::Ask }
  let(:arguments) { ['--bg', '--name', 'robin'] }
  let(:command) { [described_class::UNSET, 'claude', *arguments] }
  let(:failure) { Object.new }
  let(:output) { ["Workspace not trusted.\n", "warning: slow start\n"] }
  let(:question) { Object.new }
  let(:job) { described_class.start(*arguments, chdir: '/fig') }

  before do
    stub(child).folder?('/fig') { true }
    stub(child).capture3(*command, chdir: '/fig') { [*output, failure] }
    stub(failure).success? { false }
    stub(ask).terminal? { true }
    stub(ask).new(arguments, '/fig', 'warning: slow start') { question }
    stub(question).call { 'backgrounded · 2b3c4d5e' }
  end

  it 'asks when the refusal is on stdout and a warning on stderr' do
    expect(job).to eq 'backgrounded · 2b3c4d5e'
  end
end
