require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/attempt'

describe Dude::Helpers::Attempt do
  let(:sut) { described_class }

  it 'returns true when the block runs' do
    expect(sut.call('otter') { nil }).to eq(true)
  end

  it 'prints no session for the name and returns false' do
    result = nil
    expect { result = sut.no_session('otter') }.to output(
      "failed: no session: otter\n"
    ).to_stdout
    expect(result).to eq(false)
  end

  it 'returns true when the silo is found' do
    expect(sut.found('otter', 'p1')).to eq(true)
  end

  it 'prints no session and returns false when the silo is not found' do
    result = nil
    expect { result = sut.found('otter', nil) }.to output(
      "failed: no session: otter\n"
    ).to_stdout
    expect(result).to eq(false)
  end

  it 'prints the failure with the name and returns false' do
    result = nil
    expect do
      result = sut.call('otter') { raise Dude::Silo::Claude::Failed, 'no room' }
    end.to output("failed: otter: no room\n").to_stdout
    expect(result).to eq(false)
  end

  describe '.session' do
    it 'runs the block and returns true when the silo has an id' do
      ran = false
      expect(sut.session('otter', 's1') { ran = true }).to eq(true)
      expect(ran).to eq(true)
    end

    it 'prints no session, skips the block and returns false without an id' do
      ran = false
      result = nil
      expect { result = sut.session('otter', nil) { ran = true } }.to output(
        "failed: no session: otter\n"
      ).to_stdout
      expect(result).to eq(false)
      expect(ran).to eq(false)
    end

    it 'prints the failure and returns false when the block fails' do
      result = nil
      expect do
        result = sut.session('otter', 's1') do
          raise Dude::Silo::Claude::Failed, 'no room'
        end
      end.to output("failed: otter: no room\n").to_stdout
      expect(result).to eq(false)
    end
  end
end
