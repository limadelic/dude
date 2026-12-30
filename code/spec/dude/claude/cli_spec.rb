require_relative '../../spec_helper'
require_relative '../../../lib/dude/claude/cli'

module Dude
  describe Claude::Cli do
    let(:arguments) { ['--bg', '--name', 'robin'] }
    let(:command) { [Claude::Call::UNSET, 'claude', *arguments] }
    let(:failure) { Object.new }
    let(:output) { ["Workspace not trusted.\n", "warning: slow start\n"] }
    let(:question) { Object.new }
    let(:job) { described_class.start(*arguments, chdir: '/fig') }

    before do
      stub(Files).directory?('/fig') { true }
      stub(Shell).capture3(*command, chdir: '/fig') { [*output, failure] }
      stub(failure).success? { false }
      stub(Claude::Trust).terminal? { true }
      stub(Claude::Trust).new(
        arguments, '/fig', 'warning: slow start'
      ) { question }
      stub(question).call { 'backgrounded · 2b3c4d5e' }
    end

    it 'asks when the refusal is on stdout and a warning on stderr' do
      expect(job).to eq 'backgrounded · 2b3c4d5e'
    end
  end
end
