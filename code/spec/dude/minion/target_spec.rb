require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

module Dude
  describe Minion::Target do
    let(:session) { Object.new }
    let(:roster) { Object.new }
    let(:parked) { Object.new }
    let(:rows) { [] }

    before do
      stub(roster).known { rows }
      stub(parked).read { { 'hare' => {} } }
    end

    def target(name, asked = nil)
      stub(session).name { name }
      described_class.new(asked, session, roster, parked).name
    end

    context 'with a roster' do
      before { stub(roster).load { rows.push('reed', 'reed ⑂ feat') } }

      it('is a known dude') { expect(target('reed')).to eq 'reed' }
      it('is a fork') { expect(target('reed ⑂ feat')).to eq 'reed ⑂ feat' }
      it('is a parked dude') { expect(target('hare')).to eq 'hare' }
      it('is dude') { expect(target('dude')).to eq 'dude' }
      it('is not a plain session') { expect(target('bee')).to be_nil }
      it('is not a session with no name') { expect(target(nil)).to be_nil }
      it('is the asked dude') { expect(target('reed', 'reed')).to eq 'reed' }
      it('is not another dude') { expect(target('reed', 'dude')).to be_nil }
      it('is not its fork') { expect(target('reed ⑂ feat', 'reed')).to be_nil }
      it('is not the asked dude') { expect(target(nil, 'reed')).to be_nil }
      it('is any asked name') { expect(target('bee', 'bee')).to eq 'bee' }
    end

    context 'with no name' do
      before { dont_allow(roster).load }

      it('is nobody without asking the roster') do
        expect(target(nil)).to be_nil
      end
    end
  end
end
