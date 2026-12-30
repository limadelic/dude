require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/removed_sentence'

module Dude
  module Dudes
    describe Roster::RemovedSentence do
      let(:rows) { { 'dude' => {}, 'plum.finch' => { 'dom' => 'plum' } } }
      let(:doms) { { 'plum' => { 'removed' => true }, 'fig' => {} } }
      let(:registry) { stub!.removed_rows { rows }.subject }
      let(:text) { 'dude is removed, bring it back with: dude dude on' }
      let(:pf) { 'plum.finch' }
      let(:cmd) { 'dude dom plum -rm' }

      before { stub(registry).all_doms { doms } }

      def sentence(name) = described_class.new(name, registry).call

      def back(name) = "#{name} is removed, bring it back with: #{cmd}"

      it('says a dude is removed') { expect(sentence('dude')).to eq(text) }

      it('says a name that never was is no dude') do
        expect(sentence('fig')).to eq('no dude named fig')
      end

      it('says the dom of a dude') { expect(sentence(pf)).to eq(back(pf)) }
    end
  end
end
