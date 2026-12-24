require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/job_row'

describe Dude::Silo::JobRow do
  let(:rows) do
    [
      { 'id' => '7f1a2b30', 'sessionId' => '7f1a2b30-3001' },
      { 'id' => '7f1a2b30', 'sessionId' => '7f1a2b30-3002' }
    ]
  end

  describe '.find' do
    it 'finds nothing without a session' do
      expect(described_class.find(rows, nil)).to be_nil
    end

    it 'finds the row of the exact session first' do
      expect(described_class.find(rows, '7f1a2b30-3002')).to eq(rows[1])
    end

    it 'finds the first row of the job id when the session is not there' do
      expect(described_class.find(rows, '7f1a2b30-3009')).to eq(rows[0])
    end

    it 'finds nothing when neither the session nor the job id is there' do
      expect(described_class.find(rows, '1a2b3c4d-0000')).to be_nil
    end
  end
end
