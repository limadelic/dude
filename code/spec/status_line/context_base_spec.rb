require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/context_base'

describe Dude::StatusLine::ContextBase do
  include RR::DSL

  let(:sut) { described_class.new({ 'session_id' => 'sid' }, context_pct) }
  let(:context_pct) { 25 }
  let(:home) { '/fixture/home/.claude' }
  let(:home_status) { {} }
  let(:saves) { [] }

  before do
    stub(Dude::StatusLine::StatusFile).home { home }
    stub(Dude::StatusLine::StatusFile).load(home) { home_status.dup }
    stub(Dude::StatusLine::StatusFile)
      .save(anything, anything) { |dir, status| saves << [dir, status] }
  end

  def saved_base
    saves.last.last['base']
  end

  context 'without a stored base' do
    it 'stores the current usage as the base of the session' do
      sut.tick
      expect(saved_base).to eq('sid' => 25)
    end

    it 'saves the base file once' do
      sut.tick
      expect(saves.size).to eq(1)
    end

    it 'returns the current usage as the base' do
      expect(sut.tick).to eq(25)
    end
  end

  context 'without a stored base and no usage yet' do
    let(:context_pct) { 0 }

    it 'returns 0 as the base' do
      expect(sut.tick).to eq(0)
    end

    it 'saves no base file' do
      sut.tick
      expect(saves).to be_empty
    end
  end

  context 'with a stored base for the session' do
    let(:home_status) { { 'base' => { 'sid' => 10 } } }
    let(:context_pct) { 60 }

    it 'returns the stored base while the usage changes' do
      expect(sut.tick).to eq(10)
    end

    it 'does not save the base file while its entry exists' do
      sut.tick
      expect(saves).to be_empty
    end

    context 'with usage 0' do
      let(:context_pct) { 0 }

      it 'keeps the stored base' do
        expect(sut.tick).to eq(10)
      end

      it 'saves no base file' do
        sut.tick
        expect(saves).to be_empty
      end
    end
  end

  context 'with a stored base above the usage' do
    let(:home_status) { { 'base' => { 'sid' => 98, 'other' => 10 } } }
    let(:context_pct) { 38 }

    it 'returns the current usage as the base' do
      expect(sut.tick).to eq(38)
    end

    it 'stores the current usage and keeps the other bases' do
      sut.tick
      expect(saved_base).to eq('sid' => 38, 'other' => 10)
    end
  end

  context 'with the base of another session in the file' do
    let(:home_status) { { 'base' => { 'other' => 10 } } }

    it 'keeps the other base and stores its own' do
      sut.tick
      expect(saved_base).to eq('other' => 10, 'sid' => 25)
    end

    it 'returns the current usage as the base of the session' do
      expect(sut.tick).to eq(25)
    end
  end

  context 'with the old number form of the base' do
    let(:home_status) { { 'base' => 10 } }

    it 'replaces it with a map of the session' do
      sut.tick
      expect(saved_base).to eq('sid' => 25)
    end

    it 'returns the current usage as the base' do
      expect(sut.tick).to eq(25)
    end
  end
end
