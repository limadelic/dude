require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/checks/paths'

module Dude
  module Dudes
    module Checks
      describe Paths do
        let(:agents) { Object.new }
        let(:resolver) { Object.new }
        let(:resolved) { Object.new }
        let(:path) { '/fixture/gnat/CLAUDE.local.md' }
        let(:there) { true }
        let(:row) { { 'name' => 'moth.gnat', 'cwd' => '/fixture/gnat' } }
        let(:rows) { [row] }
        let(:input) { row }
        let(:sut) do
          described_class.new(agents: agents, resolver: resolver)
        end

        before do
          stub(agents).rows('--all') { rows }
          stub(resolver).new(input, nil) { resolved }
          stub(resolved).path { path }
          stub(Files).exist?('/fixture/gnat/CLAUDE.local.md') { there }
        end

        context 'when claude lists the dude' do
          it 'finds its local from the cwd of its row' do
            expect(sut.of('moth.gnat')).to eq(path)
          end
        end

        context 'when claude does not list the dude' do
          let(:rows) { [] }
          let(:input) { { 'name' => 'moth.gnat', 'cwd' => nil } }

          it 'finds its local from the name only' do
            expect(sut.of('moth.gnat')).to eq(path)
          end
        end

        context 'when the local is not there' do
          let(:there) { false }

          it('gives nothing') { expect(sut.of('moth.gnat')).to be_nil }
        end

        context 'when the dude has no path' do
          let(:path) { nil }

          it('gives nothing') { expect(sut.of('moth.gnat')).to be_nil }
        end
      end
    end
  end
end
