require_relative '../spec_helper'
require_relative '../../lib/dude/refusal'

describe Dude::Refusal do
  let(:sut) { described_class.new('x') }

  it('says failed: and the text') { expect(sut.message).to eq 'failed: x' }
  it('exits with status 1') { expect(sut.status).to eq 1 }
end
