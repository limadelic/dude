require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/claude'

module Dude
  module Dudes
    class Claude
      describe Claude do
        let(:child) { Shell }
        let(:ask) { Ask }
        let(:arguments) { ['--bg', '--name', 'robin'] }
        let(:command) { [UNSET, 'claude', *arguments] }
        let(:failure) { Object.new }
        let(:output) { ["Workspace not trusted.\n", "warning: slow start\n"] }
        let(:question) { Object.new }
        let(:job) { described_class.start(*arguments, chdir: '/fig') }

        before do
          stub(Files).directory?('/fig') { true }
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
    end
  end
end
