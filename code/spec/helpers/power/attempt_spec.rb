require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/attempt'

describe Dude::Helpers::Power::Attempt do
  include RR::DSL

  let(:sut) { described_class }
  let(:line) { 'failed: no session: otter' }

  describe '.call' do
    context 'when the block runs' do
      let(:result) { sut.call('otter') { nil } }

      it('returns true') { expect(result).to eq true }
    end

    context 'when the block fails' do
      let(:failed) { Dude::Dudes::Claude::Failed }
      let(:result) { sut.call('otter') { raise failed, 'no room' } }

      before { mock($stdout).puts('failed: otter: no room') }

      it('prints the failure and returns false') { expect(result).to eq false }
    end
  end

  describe '.found' do
    context 'when the dude is found' do
      let(:result) { sut.found('otter', 'p1') }

      it('returns true') { expect(result).to eq true }
    end

    context 'when the dude is not found' do
      let(:result) { sut.found('otter', nil) }

      before { mock($stdout).puts(line) }

      it('prints no session and returns false') { expect(result).to eq false }
    end
  end

  describe '.no_session' do
    let(:result) { sut.no_session('otter') }

    before { mock($stdout).puts(line) }

    it('prints no session and returns false') { expect(result).to eq false }
  end
end
