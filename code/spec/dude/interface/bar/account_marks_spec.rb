require_relative '../../../spec_helper'
require 'dude/interface/bar/account_marks'

module Dude
  module Interface
    describe Bar::AccountMarks do
      let(:kit) { described_class }
      let(:marks) { { 'ham@' => '🐹', 'mus@' => '🐭' } }
      let(:ham) { 'ham@x.test' }
      let(:changed) { kit.merge(marks, ham, '🐙') }
      let(:added) { kit.merge(marks, 'zed@x', '🎪') }

      before do
        stub(Files).read(kit.file, encoding: 'UTF-8') { JSON.generate(marks) }
        stub(Files).save(kit.file, marks.merge('ham@' => '🐙')) { :saved }
      end

      it('reads the marks') { expect(kit.read).to eq(marks) }
      it('finds the key') { expect(kit.key(marks, ham)).to eq('ham@') }
      it('finds no key') { expect(kit.key(marks, 'zed@x')).to be_nil }

      it('changes a mark') { expect(changed['ham@']).to eq('🐙') }
      it('keeps the others') { expect(changed['mus@']).to eq('🐭') }
      it('adds the whole email') { expect(added['zed@x']).to eq('🎪') }

      it('saves the merge') { expect(kit.set(ham, '🐙')).to eq :saved }
    end
  end
end
