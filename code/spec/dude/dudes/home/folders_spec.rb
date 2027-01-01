require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/home/folders'

module Dude
  module Dudes
    describe Home::Folders do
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
        it 'takes the home of the row, then the dude folders' do
          expect(sut.all).to eq(['/fig/otter', silos, dudes])
        end

        context 'when the row has no home' do
          let(:row) { { 'dom' => 'fig' } }

          it 'takes only the dude folders' do
            expect(sut.all).to eq([silos, dudes])
          end
        end

        context 'when the owner is the don of the dom' do
          let(:doms) { { 'fig' => { 'path' => '/fig', 'don' => 'otter' } } }

          it 'takes the dom path last' do
            expect(sut.all).to eq(['/fig/otter', silos, dudes, '/fig'])
          end
        end

        context 'when the dom path has HOME' do
          let(:doms) { { 'fig' => { 'path' => '$HOME/fig' } } }

          before { stub(Env).home { '/fixture/home' } }

          it 'takes the dude folders under the home' do
            expect(sut.all.last).to eq('/fixture/home/fig/.claude/dudes/otter')
          end
        end

        context 'when the dom has no path' do
          let(:doms) { { 'fig' => {} } }

          it 'takes only the home' do
            expect(sut.all).to eq(['/fig/otter'])
          end
        end

        context 'when the owner is an idol' do
          let(:owner) { 'fig.oak' }
          let(:row) { { 'type' => 'idol', 'dom' => 'fig', 'home' => '/bob' } }

          it 'takes the role dude folders of the dom' do
            expect(sut.all.last).to eq('/fig/.claude/dudes/fig.oak')
          end
        end

        context 'when the idol is not of the dom' do
          let(:owner) { 'oak' }
          let(:row) { { 'type' => 'idol', 'dom' => 'fig', 'home' => '/bob' } }

          it 'takes only the home' do
            expect(sut.all).to eq(['/bob'])
          end
        end
      end
    end
  end
end
