require_relative '../spec_helper'
require_relative '../../lib/dude/refusal'

module Dude
  describe Refusal do
    let(:sut) { described_class.new('x') }

    it('says the text') { expect(sut.message).to eq 'x' }
    it('exits with status 1') { expect(sut.status).to eq 1 }
  end
end
