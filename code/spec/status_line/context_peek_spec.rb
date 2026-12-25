require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/context_base'

describe Dude::StatusLine::ContextBase, '#peek' do
  include RR::DSL

  let(:sut) { described_class.new({ 'session_id' => 'sid' }, 40) }
  let(:home_status) { {} }

  before do
    stub(Dude::StatusLine::StatusFile).home { '/fixture/home/.claude' }
    stub(Dude::StatusLine::StatusFile).load(anything) { home_status.dup }
    dont_allow(Dude::StatusLine::StatusFile).save(anything, anything)
  end

  context 'with a stored base of the session' do
    let(:home_status) { { 'base' => { 'sid' => 25 } } }

    it 'returns that base' do
      expect(sut.peek).to eq(25)
    end
  end

  context 'with no stored base' do
    it 'returns zero' do
      expect(sut.peek).to eq(0)
    end
  end

  context 'with a base of another session only' do
    let(:home_status) { { 'base' => { 'other' => 9 } } }

    it 'returns zero' do
      expect(sut.peek).to eq(0)
    end
  end

  context 'with a base that is not a hash' do
    let(:home_status) { { 'base' => 'x' } }

    it 'returns zero' do
      expect(sut.peek).to eq(0)
    end
  end
end
