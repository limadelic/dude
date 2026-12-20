require_relative '../spec_helper'

describe SpawnGuard do
  it 'raises for a transcript scan before any process starts' do
    expect { Process.spawn('/nowhere/dude', 'transcript', 'scan', out: File::NULL) }
      .to raise_error(SpawnGuardError, /transcript scan/)
  end

  describe 'a harmless spawn' do
    let(:pid) { Process.spawn('true', out: File::NULL, err: File::NULL) }

    after { Process.wait(pid) }

    it 'lets it through with options' do
      expect(pid).to be_positive
    end
  end
end
