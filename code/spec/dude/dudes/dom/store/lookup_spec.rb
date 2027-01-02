require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/dom/store'
require_relative '../../../../examples/store_stubs'

module Dude
  module Dudes
    module Dom
      describe Store do
        include_context 'with the doms of the store'

        let(:removed_dom) { { 'label' => '🌳 elm', 'removed' => true } }

        describe '#on_home' do
          let(:home) { { 'label' => '~/dom/dude🎳', 'path' => '/fixture/home' } }

          before do
            stub(Jobs::Place).home? { |path| path == '/fixture/home' }
          end

          context 'when the folder is the home and a dom is on it' do
            before do
              stub(Env).here { '/fixture/home' }
              stub(registry).all_doms { dude_doms.merge('dude' => home) }
            end

            it('names the dom on the home') { expect(sut.on_home).to eq 'dude' }
          end

          context 'when the folder is the home and no dom is on it' do
            before { stub(Env).here { '/fixture/home' } }

            it('names no dom') { expect(sut.on_home).to be_nil }
          end

          context 'when the folder is not the home' do
            before { stub(Env).here { '/fixture/elsewhere' } }

            it('names no dom') { expect(sut.on_home).to be_nil }
          end
        end

        describe '#known?' do
          it 'is true for a dom in the roster' do
            expect(sut.known?('beta')).to be(true)
          end

          it 'is false for an unknown dom' do
            expect(sut.known?('nobody')).to be(false)
          end

          context 'when the dom is removed' do
            let(:dude_doms) { { 'elm' => removed_dom } }

            it('is true') { expect(sut.known?('elm')).to be(true) }
          end
        end

        describe '.new' do
          before { mock(Roster::Reader).new { registry } }

          it 'lists the doms of the default registry' do
            expect(described_class.new.names).to eq(%w[alpha beta])
          end
        end

        describe '#names' do
          it 'lists the dom names' do
            expect(sut.names).to eq(%w[alpha beta])
          end
        end
      end
    end
  end
end
