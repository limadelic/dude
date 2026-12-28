require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/runner'

module Dude
  module StatusLine
    describe Runner, 'saved log' do
      let(:session) do
        {
          'session_id' => 'sid',
          'context_window' => { 'used_percentage' => 43 }
        }
      end
      let(:bars) { Object.new }
      let(:saved) { { 'log' => { 'tokens' => 65_130 } } }
      let(:log) { nil }
      let(:sut) do
        described_class.new(
          session.to_json, window: '200000', log: log, bars: bars
        )
      end
      let(:line) { sut.draw(%w[context]) }

      before { stub(bars).read('sid') { saved } }

      it 'draws the context from the log saved for the session' do
        expect(line).to include('████▓')
      end

      context 'with the status file closed' do
        before { dont_allow(StatusFile).load }

        it('draws the context') { expect(line).to include('████▓') }
      end

      context 'when no bar is saved' do
        let(:saved) { nil }

        it 'draws the context of the session' do
          expect(line).to include('████░')
        end
      end

      context 'when the log is given' do
        let(:log) { { 'tokens' => 16_700 } }

        it 'draws the given log' do
          expect(line).to include('█▓▓▓')
        end
      end
    end
  end
end
