require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/dom/jobs/relabel'

module Dude
  module Dudes
    describe Dom::Jobs::Relabel do
      let(:sut) { described_class.new('reef', folder, store) }
      let(:folder) { Object.new }
      let(:store) { Object.new }
      let(:own) { { 'name' => 'reef', 'label' => '~/dom/reef  🐠' } }
      let(:fork) { { 'name' => 'reef ⑂ kit', 'label' => '~/dom/reef ⑂ kit' } }
      let(:doms) { [own] }

      before do
        stub(store).load { doms }
        stub(Env).home { '/h' }
        stub(Files).real('/h') { '/h' }
      end

      describe 'to the home' do
        before do
          stub(folder).target('reef  🐠') { '/old' }
          mock(folder).aim('reef  🐠', '/old')
        end

        it('aims the label at the old folder') { sut.call('/old', '/h') }
      end

      describe 'to another folder' do
        before do
          stub(folder).target('reef  🐠') { '/old' }
          mock(folder).aim('reef  🐠', 'reef')
        end

        it('aims the label at the dom name') { sut.call('/old', '/fig') }
      end

      describe 'a fork that leads to the dom, to the home' do
        let(:doms) { [own, fork] }

        before do
          stub(folder).target('reef  🐠') { '/old' }
          stub(folder).target('reef ⑂ kit') { 'reef' }
          mock(folder).aim('reef  🐠', '/old')
          mock(folder).aim('reef ⑂ kit', '/old')
        end

        it('follows the dom') { sut.call('/old', '/h') }
      end

      describe 'a fork that leads to the old folder, to another folder' do
        let(:doms) { [own, fork] }

        before do
          stub(folder).target('reef  🐠') { '/h' }
          stub(folder).target('reef ⑂ kit') { '/h' }
          mock(folder).aim('reef  🐠', 'reef')
          mock(folder).aim('reef ⑂ kit', 'reef')
        end

        it('follows the dom') { sut.call('/h', '/fig') }
      end

      describe 'a fork that leads to the old folder, after a move home' do
        let(:doms) { [own, fork] }

        before do
          stub(folder).target('reef  🐠') { '/old' }
          stub(folder).target('reef ⑂ kit') { '/old' }
          mock(folder).aim('reef  🐠', 'reef')
          mock(folder).aim('reef ⑂ kit', 'reef')
        end

        it('follows the dom') { sut.call('/h', '/fig') }
      end

      describe 'a label that is the name link' do
        let(:doms) { [{ 'name' => 'reef', 'label' => '~/dom/reef' }] }

        before do
          stub(folder).target('reef') { '/old' }
          dont_allow(folder).aim
        end

        it('is not aimed') { sut.call('/old', '/fig') }
      end

      describe 'a dom with no label' do
        let(:doms) { [{ 'name' => 'reef' }] }

        before { dont_allow(folder).aim }

        it('is not aimed') { sut.call('/old', '/fig') }
      end

      describe 'a fork that leads elsewhere' do
        let(:doms) { [own, fork] }

        before do
          stub(folder).target('reef  🐠') { '/old' }
          stub(folder).target('reef ⑂ kit') { '/elsewhere' }
          mock(folder).aim('reef  🐠', 'reef')
        end

        it('is not moved') { sut.call('/old', '/fig') }
      end

      describe 'the forks it returns' do
        let(:doms) { [own, fork] }
        let(:forks) { sut.call('/old', '/fig') }

        before do
          stub(folder).target('reef  🐠') { '/old' }
          stub(folder).target('reef ⑂ kit') { 'reef' }
          mock(folder).aim('reef  🐠', 'reef')
          mock(folder).aim('reef ⑂ kit', 'reef')
        end

        it('are the forks that follow') { expect(forks).to eq ['reef ⑂ kit'] }
      end
    end
  end
end
