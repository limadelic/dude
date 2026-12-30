require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/talk/home_file'

module Dude
  module Dudes
    module Talk
      describe HomeFile, '.session' do
        let(:text) { '{"session_id":"f1"}' }

        before { stub(Terminal).read { text } }

        it('reads the session id of the hook') do
          expect(described_class.session).to eq('f1')
        end

        context 'when no input comes' do
          let(:text) { '' }

          it('gives nil') { expect(described_class.session).to be_nil }
        end

        context 'when the input is not JSON' do
          let(:text) { 'x' }

          it('gives nil') { expect(described_class.session).to be_nil }
        end
      end
    end
  end
end
