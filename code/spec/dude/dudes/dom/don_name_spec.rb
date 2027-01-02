require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/dom/don_name'

module Dude
  module Dudes
    module Dom
      describe DonName do
        let(:sut) { described_class.new('zoo', registry) }
        let(:registry) { Object.new }
        let(:store) { Object.new }
        let(:don) { Object.new }
        let(:marks) { {} }
        let(:roster) { {} }
        let(:listed) { [zoo_entry] }
        let(:zoo_entry) { { 'name' => 'zoo', 'path' => '~/zoo' } }
        let(:other_entry) { { 'name' => 'ant', 'path' => '~/ant' } }
        let(:zoo_roster) { { 'zoo' => { 'dom' => 'zoo', 'type' => 'core' } } }
        let(:path) { '/home/user/zoo' }
        let(:claimed) { nil }

        before do
          stub(registry).doms { marks }
          stub(registry).roster { roster }
          stub(Store).new(registry) { store }
          stub(store).load { listed }
          stub(store).path_of(zoo_entry) { path }
          stub(Don).new(path) { don }
          stub(don).name { claimed }
        end

        describe '#call' do
          context 'when the roster has the dude of the dom' do
            let(:roster) { zoo_roster }

            context 'and marks a don on the dom' do
              let(:marks) { { 'zoo' => { 'don' => 'yak' } } }

              it 'takes the marked don' do
                expect(sut.call).to eq('yak')
              end

              context 'and CLAUDE.md claims another' do
                let(:claimed) { 'ant' }

                it 'takes the marked don over the CLAUDE.md don' do
                  expect(sut.call).to eq('yak')
                end
              end
            end

            it 'takes the dude with the dom name when nothing marks a don' do
              expect(sut.call).to eq('zoo')
            end

            context 'and CLAUDE.md claims another' do
              let(:claimed) { 'ant' }

              it 'takes the dude with the dom name over the CLAUDE.md don' do
                expect(sut.call).to eq('zoo')
              end
            end
          end

          context 'when the roster names no dude for the dom' do
            let(:claimed) { 'ant' }

            it 'takes the don that the CLAUDE.md of the dom path names' do
              expect(sut.call).to eq('ant')
            end
          end

          context 'when neither the roster nor CLAUDE.md names a don' do
            it 'takes the dom name' do
              expect(sut.call).to eq('zoo')
            end
          end

          context 'when the dom store has no entry for the dom' do
            let(:listed) { [] }
            let(:claimed) { 'ant' }

            it 'skips CLAUDE.md and takes the dom name' do
              expect(sut.call).to eq('zoo')
            end
          end

          context 'when the dom entry has no path' do
            let(:path) { nil }
            let(:claimed) { 'ant' }

            it 'skips CLAUDE.md and takes the dom name' do
              expect(sut.call).to eq('zoo')
            end
          end

          context 'when the store lists another dom before the dom' do
            let(:listed) { [other_entry, zoo_entry] }
            let(:claimed) { 'ant' }

            it 'takes the CLAUDE.md don of the dom, not of the other' do
              expect(sut.call).to eq('ant')
            end
          end
        end
      end
    end
  end
end
