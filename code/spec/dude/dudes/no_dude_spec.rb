require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/no_dude'

module Dude
  module Dudes
    describe NoDude do
      let(:rows) do
        {
          'dude' => {},
          'plum.finch' => { 'dom' => 'plum' },
          'plum.finch ⑂ tern' => { 'parent' => 'plum.finch', 'fork' => 'tern' }
        }
      end
      let(:doms) { { 'plum' => { 'removed' => true }, 'fig' => {} } }
      let(:registry) { stub!.removed_rows { rows }.subject }
      let(:text) { 'dude is removed, bring it back with: dude dude on' }
      let(:pf) { 'plum.finch' }
      let(:fork) { 'plum.finch ⑂ tern' }
      let(:cmd) { 'dude dom plum -rm' }

      let(:parentage) { Object.new }
      let(:trash) { { 'plum.wren' => { 'dom' => 'plum' } } }

      before do
        stub(registry).trashed_rows { trash }
        stub(registry).all_doms { doms }
        stub(registry).parentage { parentage }
        stub(parentage).dom('dude') { nil }
        stub(parentage).dom(pf) { 'plum' }
        stub(parentage).dom(fork) { 'plum' }
      end

      def sentence(name) = NoDude.named(name, registry).message

      def refusal(name) = NoDude.named(name, registry)

      def back(name) = "#{name} is removed, bring it back with: #{cmd}"

      def fresh(name) = "no dude named #{name}, type: dude new #{name}, " \
        'or dude help for the commands'

      def unknown(name) = NoDude.stray(name, registry).message

      it('says a dude is removed') { expect(sentence('dude')).to eq(text) }

      it('says a name that never was is no dude') do
        expect(sentence('fig')).to eq('no dude named fig')
      end

      it('says what to type for a name no dude has') do
        expect(unknown('fig')).to eq(fresh('fig'))
      end

      it('says a removed name') { expect(unknown(pf)).to eq(back(pf)) }

      it('makes no dude named a name') do
        expect(NoDude.unknown('fig').message).to eq('no dude named fig')
      end

      it('says the dom of a dude') { expect(sentence(pf)).to eq(back(pf)) }

      it('says the dom of a fork') { expect(sentence(fork)).to eq(back(fork)) }

      it('is no NoDude') { expect(refusal('plum.wren')).not_to be_a(NoDude) }

      it('says the dom of a dude in the trash') do
        expect(sentence('plum.wren')).to eq(back('plum.wren'))
      end
    end
  end
end
