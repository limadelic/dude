require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/folders'

module Dude
  module Dudes
    describe Roster::Folders do
      let(:sut) { described_class.new(owner, row, registry) }
      let(:owner) { 'otter' }
      let(:row) { { 'home' => '/fig/otter', 'dom' => 'fig' } }
      let(:doms) { { 'fig' => { 'path' => '/fig' } } }
      let(:registry) { Object.new }
      let(:silos) { '/fig/.claude/silos/otter' }
      let(:dudes) { '/fig/.claude/dudes/otter' }

      before do
        stub(registry).roster { {} }
        stub(registry).doms { doms }
        stub(registry).load
        stub(registry).all_doms { {} }
      end

      describe '#all' do
        let(:got) { sut.all }
        let(:want) { ['/fig/otter', silos, dudes] }

        it('takes the home, then the dude folders') { expect(got).to eq(want) }

        context 'when the row has no home' do
          let(:row) { { 'dom' => 'fig' } }
          let(:want) { [silos, dudes] }

          it('takes only the dude folders') { expect(got).to eq(want) }
        end

        context 'when the owner is the don of the dom' do
          let(:doms) { { 'fig' => { 'path' => '/fig', 'don' => 'otter' } } }
          let(:want) { ['/fig/otter', silos, dudes, '/fig'] }

          it('takes the dom path last') { expect(got).to eq(want) }
        end

        context 'when the dom path has HOME' do
          let(:doms) { { 'fig' => { 'path' => '$HOME/fig' } } }
          let(:got) { sut.all.last }
          let(:want) { '/fixture/home/fig/.claude/dudes/otter' }

          before { stub(Env).home { '/fixture/home' } }

          it('takes the dude folders in the dom') { expect(got).to eq(want) }
        end

        context 'when the dom has no path' do
          let(:doms) { { 'fig' => {} } }
          let(:want) { ['/fig/otter'] }

          it('takes only the home') { expect(got).to eq(want) }
        end

        context 'when the owner is an idol' do
          let(:owner) { 'fig.oak' }
          let(:row) { { 'type' => 'idol', 'dom' => 'fig', 'home' => '/bob' } }
          let(:got) { sut.all.last }
          let(:want) { '/fig/.claude/dudes/fig.oak' }

          it('takes the role dude of the dom') { expect(got).to eq(want) }
        end

        context 'when the idol is not of the dom' do
          let(:owner) { 'oak' }
          let(:row) { { 'type' => 'idol', 'dom' => 'fig', 'home' => '/bob' } }
          let(:want) { ['/bob'] }

          it('takes only the home') { expect(got).to eq(want) }
        end
      end
    end
  end
end
