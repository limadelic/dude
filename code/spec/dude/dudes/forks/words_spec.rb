require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/forks/words'

describe Dude::Dudes::Forks::Words do
  let(:words) { described_class.new('otter ⑂ kit') }
  let(:error) { RuntimeError.new('no paint') }
  let(:signal) { SignalException.new('TERM') }

  it 'says that the fork is made' do
    expect(words.made).to eq('made: otter ⑂ kit')
  end

  it 'says why the fork failed' do
    expect(words.failed(error)).to eq('failed: otter ⑂ kit: no paint')
  end

  it 'says that the fork was interrupted' do
    expect(words.failed(signal)).to eq('failed: interrupted')
  end
end
