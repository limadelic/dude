require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/sleep/run/row'

describe Dude::Dudes::Sleep::Run::Row do
  let(:rows) do
    [
      { 'id' => '7f1a2b30', 'name' => 'wren', 'sessionId' => '7f1a2b30-3001' },
      { 'id' => '7f1a2b31', 'name' => 'fig', 'sessionId' => '7f1a2b31-3001' }
    ]
  end
  let(:stopped) do
    [
      {
        'id' => 's1', 'name' => 'wren', 'state' => 'stopped',
        'sessionId' => 's1-1'
      }
    ]
  end

  describe '.find' do
    it 'finds nothing without a session' do
      expect(described_class.find(rows, nil, 'wren')).to be_nil
    end

    it 'finds the row of the exact session' do
      found = described_class.find(rows, '7f1a2b30-3001', 'wren')
      expect(found).to eq(rows[0])
    end

    it 'finds the row of the job id when the name is the same' do
      found = described_class.find(rows, '7f1a2b30-3009', 'wren')
      expect(found).to eq(rows[0])
    end

    it 'finds nothing by job id when the name is another dude' do
      expect(described_class.find(rows, '7f1a2b30-3009', 'fig')).to be_nil
    end

    it 'finds the job id of a live job that has no session' do
      unset = [{ 'id' => '7f1a2b33', 'name' => 'wren', 'sessionId' => nil }]
      expect(described_class.find(unset, '7f1a2b33-3001', 'wren'))
        .to eq(unset[0])
    end

    it 'finds nothing when neither the session nor the job id is there' do
      expect(described_class.find(rows, '1a2b3c4d-0', 'wren')).to be_nil
    end

    it 'refuses a dude with two live jobs' do
      extra = { 'id' => '7f1a2b32', 'name' => 'wren', 'sessionId' => 'w2' }
      two = rows + [extra]
      expect { described_class.find(two, 'w2', 'wren') }
        .to raise_error(
          Dude::Dudes::Claude::Busy,
          '2 sessions: 7f1a2b30, 7f1a2b32'
        )
    end

    it 'finds a stopped job of the name without a refusal' do
      expect(described_class.find(stopped, 's1-1', 'wren')).to eq(stopped[0])
    end
  end

  describe '.session' do
    it 'gives the session of the live job of the name' do
      expect(
        described_class.session(
          rows, 'wren',
          'old'
        )
      ).to eq('7f1a2b30-3001')
    end

    it 'gives the id when the live job has no session' do
      unset = [{ 'id' => 'u1', 'name' => 'wren', 'sessionId' => nil }]
      expect(described_class.session(unset, 'wren', 'old')).to eq('old')
    end

    it 'gives the id when no job has the name' do
      expect(described_class.session(rows, 'moth', 'old')).to eq('old')
    end
  end
end
