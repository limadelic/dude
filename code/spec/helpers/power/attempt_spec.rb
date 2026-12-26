require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/attempt'

describe Dude::Helpers::Power::Attempt do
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

  it 'returns true when the dude is found' do
    expect(sut.found('otter', 'p1')).to eq(true)
  end

  it 'prints no session and returns false when the dude is not found' do
    result = nil
    expect { result = sut.found('otter', nil) }.to output(
      "failed: no session: otter\n"
    ).to_stdout
    expect(result).to eq(false)
  end

  it 'prints the failure with the name and returns false' do
    result = nil
    expect do
      result = sut.call('otter') { raise Dude::Dudes::Claude::Failed, 'no room' }
    end.to output("failed: otter: no room\n").to_stdout
    expect(result).to eq(false)
  end
end
