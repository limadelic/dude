require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/start_folder'

module Dude
  module Dudes
    module Birth
      describe StartFolder do
        let(:registry) { Object.new }
        let(:doms) { { 'plum' => { 'path' => '/fixture/plum' } } }
        let(:roster) do
          {
            'finch' => { 'home' => '/fixture/loon/.claude/silos/finch' },
            'wren' => { 'home' => '/fixture/loon/.claude/dudes/wren' }
          }
        end

        before do
          stub(registry).doms { doms }
          stub(registry).roster { roster }
        end

        describe '.of' do
          subject(:folder) { described_class.of(name, dom, registry) }

          context 'when the dude has a dom' do
            let(:name) { 'otter' }
            let(:dom) { 'plum' }

            it('gives the path of the dom') do
              expect(folder).to eq('/fixture/plum')
            end
          end

          context 'when the dom has a label' do
            let(:name) { 'otter' }
            let(:dom) { 'zulu' }
            let(:doms) do
              {
                'zulu' => {
                  'path' => '/fixture/zulu', 'label' => '~/dom/zulu  🦓'
                }
              }
            end

            it('gives the label of the dom expanded') do
              expect(folder).to eq(File.expand_path('~/dom/zulu  🦓'))
            end
          end

          context 'when the dude has no dom and a silos home' do
            let(:name) { 'finch' }
            let(:dom) { nil }

            it('gives the folder above the dude folder') do
              expect(folder).to eq('/fixture/loon')
            end
          end

          context 'when the dude has no dom and a dudes home' do
            let(:name) { 'wren' }
            let(:dom) { nil }

            it('gives the folder above the dudes folder') do
              expect(folder).to eq('/fixture/loon')
            end
          end

          context 'when the dude has no dom and no home' do
            let(:name) { 'moth' }
            let(:dom) { nil }

            it('gives nil') { expect(folder).to be_nil }
          end

          context 'when the dom is not in the registry' do
            let(:name) { 'finch' }
            let(:dom) { 'oak' }

            it('gives nil') { expect(folder).to be_nil }
          end
        end
      end
    end
  end
end
