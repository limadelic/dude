require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/seat'

module Dude
  module Dudes
    module Sleep
      describe Seat do
        let(:sut) { described_class.new(path, store: store, lock: lock) }
        let(:path) { '/fixture/silos.json' }
        let(:store) { Object.new }
        let(:lock) { Object.new }
        let(:assignment) { Object.new }
        let(:doms) { [] }
        let(:data) do
          {
            'dudes' => { 'fig' => { 'id' => 'f1' }, 'oak' => { 'id' => 'o1' } },
            'doms' => {}
          }
        end
        let(:saved) { {} }
        let(:dudes) { saved.fetch('dudes') }
        let(:oak2) { dudes['oak2'] }

        before do
          stub(store).read { data }
          stub(lock).hold { |&work| work.call }
          stub(Dom::Assignment).new(doms) { assignment }
          stub(assignment).dom_of({}) { nil }
        end

        describe '#call' do
          context 'when the name has no row' do
            before do
              stub(store).save { |written| saved.merge!(written) }
              sut.call('oak2', 'o2')
            end

            it('adds a solo row with the id') do
              expect(oak2).to eq('id' => 'o2', 'type' => 'solo')
            end

            it('keeps the other rows as they were') do
              expect(dudes.keys).to eq(%w[fig oak oak2])
            end
          end

          context 'when the name has a row' do
            before do
              stub(store).save { |written| saved.merge!(written) }
              sut.call('oak', 'other')
            end

            it('keeps the row that is there') do
              expect(dudes['oak']).to eq('id' => 'o1')
            end
          end

          context 'when the name is a fork' do
            before do
              dont_allow(store).save
              sut.call('oak ⑂ fig', 'o3')
            end

            it('writes no row for a fork') { expect(saved).to be_empty }
          end

          context 'when the row is in a dom' do
            let(:doms) { [{ 'name' => 'xvcd', 'path' => '/fixture/xvcd' }] }
            let(:row) { { 'name' => 'oak2', 'cwd' => '/fixture/xvcd/x' } }
            let(:want) do
              { 'id' => 'o2', 'type' => 'solo', 'dom' => 'xvcd' }
            end

            before do
              stub(store).save { |written| saved.merge!(written) }
              stub(assignment).dom_of(row) { 'xvcd' }
              sut.call('oak2', 'o2', row, doms)
            end

            it('writes the dom of the live row') { expect(oak2).to eq(want) }
          end

          context 'when no row and no doms are given' do
            let(:doms) { [{ 'name' => 'xvcd', 'path' => '/fixture/xvcd' }] }
            let(:dom_store) { Object.new }

            before do
              stub(dom_store).load { doms }
              mock(Dom::Store).new { dom_store }
              stub(store).save { |written| saved.merge!(written) }
              sut.call('oak2', 'o2')
            end

            it('takes the doms of the store') do
              expect(oak2).to eq('id' => 'o2', 'type' => 'solo')
            end
          end

          context 'when the cores are followed' do
            let(:parents) { Object.new }
            let(:sut) do
              described_class.new(
                path, store: store, parents: parents, lock: lock
              )
            end

            before do
              mock(parents).follow(data, 'dudes', ['oak2'])
            end

            it('follows the name') { sut.call('oak2', 'o2') }
          end
        end
      end
    end
  end
end
