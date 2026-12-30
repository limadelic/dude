require_relative '../../../spec_helper'
require 'dude/start/uninstall/leftover'

module Dude
  module Start
    describe Uninstall::Leftover do
      let(:sut) { described_class.new('/h', notes) }
      let(:notes) { [] }
      let(:dudes) { %w[notes.json mine ann] }
      let(:tree) { { '/h/dudes' => dudes, '/h/silos' => ['old'] } }
      let(:left) { sut.run('ann' => {}) }

      before do
        stub(Files).directory? { tree.key?(_1) }
        stub(Files).children { tree.fetch(_1) }
      end

      it 'names each file and folder that has no row, sorted' do
        expect(left).to eq(%w[dudes/mine dudes/notes.json silos/old])
      end

      context 'with a note for one' do
        let(:notes) { ['/h/silos/old (not a .claude/dudes home)'] }

        it 'does not name it again' do
          expect(left).to eq(%w[dudes/mine dudes/notes.json])
        end
      end

      context 'with a note for a name that starts the same' do
        let(:notes) { ['/h/dudes/mine2 (runs now)'] }

        it('names it') { expect(left).to include('dudes/mine') }
      end

      context 'with no folders' do
        let(:tree) { {} }

        it('names nothing') { expect(left).to eq([]) }
      end

      context 'with nothing on the disk' do
        let(:sut) { described_class.new('/no/such', notes) }

        before { stub(Files).directory? { false } }

        it('names nothing') { expect(left).to eq([]) }
      end
    end
  end
end
