require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/claude/job/state'

module Dude
  module Claude
    module Job
      describe State do
        let(:path) { '/fixture/state.json' }
        let(:data) { { 'name' => 'robin' } }
        let(:text) { JSON.generate(data) }
        let(:parsed) { described_class.read(path) }

        before { stub(Files).read(path) { text } }

        it('reads the json from the given files') { expect(parsed).to eq(data) }

        context 'by default' do
          let(:parsed) { described_class.read(path) }

          before { mock(Files).read(path) { text } }

          it('reads the json from the disk by default') do
            expect(parsed).to eq(data)
          end
        end

        context 'when the file is empty' do
          let(:text) { '' }

          let(:error) { Files::Broken }
          it('fails on empty') { expect { parsed }.to raise_error(error) }
        end
      end
    end
  end
end
