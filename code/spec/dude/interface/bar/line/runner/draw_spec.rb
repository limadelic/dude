require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/interface/bar/line/runner'

module Dude
  module Interface
    describe Bar::Line::Runner, '#draw' do
      let(:input) do
        {
          'session_id' => 'sid',
          'context_window' => { 'used_percentage' => 30 }
        }
      end
      let(:sut) { described_class.new(input.to_json, window: nil) }

      before do
        stub(Env).claude { '/fixture/home/.claude' }
      end

      it 'draws the named piece' do
        expect(sut.draw(%w[context])).to include('🧠')
      end

      it 'leaves out the pieces it was not asked for' do
        expect(sut.draw(%w[context])).not_to include('🌞')
      end

      it 'draws no line break' do
        expect(sut.draw(%w[context])).not_to include("\n")
      end
    end
  end
end
