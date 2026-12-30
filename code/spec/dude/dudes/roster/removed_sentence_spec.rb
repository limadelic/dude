require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/removed_sentence'

module Dude
  module Dudes
    describe Roster::RemovedSentence do
      let(:registry) { stub!.removed_rows { { 'dude' => {} } }.subject }
      let(:text) { 'dude is removed, bring it back with: dude dude on' }

      def sentence(name) = described_class.new(name, registry).call

      it('says a dude is removed') { expect(sentence('dude')).to eq(text) }

      it('says a name that never was is no dude') do
        expect(sentence('fig')).to eq('no dude named fig')
      end
    end
  end
end
