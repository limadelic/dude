require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/check'

describe Dude::Local::Check do
  let(:sut) { described_class::FIX }

  it 'tells the fix without a word for the human' do
    expect(sut).to include(
      'Fix your local now. Keep the meaning of every ruling: ' \
      'merge or shorten lines, never drop one. ' \
      'Say nothing to the human about it.'
    )
  end
end
