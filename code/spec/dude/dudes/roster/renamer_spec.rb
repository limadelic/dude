require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/renamer'
require 'json'

module Dude
  module Dudes
    describe Roster::Renamer do
      let(:names) { { 'otter' => 'wren', 'otter ⑂ dew' => 'wren ⑂ dew' } }
      let(:homes) { { '/homes/old' => '/homes/new' } }
      let(:dew) do
        {
          'id' => 'ot2', 'parent' => 'otter', 'fork' => 'dew',
          'home' => '/homes/old'
        }
      end
      let(:dudes) do
        {
          'otter' => { 'id' => 'ot1', 'home' => '/homes/old' },
          'otter ⑂ dew' => dew,
          'fig' => {
            'id' => 'f1', 'parent' => 'otter', 'home' => '/homes/fig'
          },
          'oak' => { 'id' => 'o1' },
          'elm' => { 'id' => 'e1', 'parent' => 'otter', 'removed' => true }
        }
      end
      let(:doms) do
        {
          'robin' => { 'label' => '🐦⑂', 'don' => 'otter' },
          'plum' => { 'label' => '🍑', 'don' => 'oak' },
          'dew' => { 'label' => '💧⑂' }
        }
      end
      let(:data) { { 'dudes' => dudes, 'doms' => doms } }
      let(:renamed) { data['dudes'] }
      let(:fork) { renamed['wren ⑂ dew'] }
      let(:rows) do
        [
          ['wren', { 'id' => 'ot1', 'home' => '/homes/new' }],
          ['wren ⑂ dew', wren_dew],
          [
            'fig',
            { 'id' => 'f1', 'parent' => 'wren', 'home' => '/homes/fig' }
          ],
          ['oak', { 'id' => 'o1' }],
          ['elm', elm]
        ]
      end
      let(:wren_dew) do
        {
          'id' => 'ot2', 'parent' => 'wren', 'fork' => 'dew',
          'home' => '/homes/new'
        }
      end
      let(:elm) { { 'id' => 'e1', 'parent' => 'wren', 'removed' => true } }

      let(:solos) { {} }
      let!(:old) { JSON.generate(data) }

      before { described_class.new(names, homes, solos).call(data) }

      it('keeps each row in its place') { expect(renamed.to_a).to eq(rows) }
      it('renames the parent of a fork') do
        expect(fork['parent']).to eq('wren')
      end
      it('keeps the fork of a fork') { expect(fork['fork']).to eq('dew') }
      it('changes each same home') do
        expect(fork['home']).to eq('/homes/new')
      end
      it('keeps a removed row removed') { expect(renamed['elm']).to eq(elm) }
      it('renames the don of a dom') do
        expect(doms['robin']['don']).to eq('wren')
      end
      it('keeps another don') { expect(doms['plum']['don']).to eq('oak') }

      it 'keeps another home' do
        expect(renamed['fig']['home']).to eq('/homes/fig')
      end

      it 'adds no parent, fork or home' do
        expect(renamed['oak']).to eq('id' => 'o1')
      end

      it 'adds no don to a dom' do
        expect(doms['dew']).to eq('label' => '💧⑂')
      end

      it 'keeps the label of a dom' do
        expect(doms['robin']['label']).to eq('🐦⑂')
      end

      context 'when a fork is renamed alone' do
        let(:names) { { 'otter ⑂ dew' => 'wren ⑂ fog' } }
        let(:fork) { renamed['wren ⑂ fog'] }

        it('takes the text after the mark') do
          expect(fork['fork']).to eq('fog')
        end
      end

      context 'when the new name has no mark' do
        let(:names) { { 'otter ⑂ dew' => 'fog' } }

        it 'takes the whole name as the fork' do
          expect(renamed['fog']['fork']).to eq('fog')
        end
      end

      context 'when a fork gets a plain name and a home' do
        let(:names) { { 'otter ⑂ dew' => 'fog' } }
        let(:solos) { { 'otter ⑂ dew' => '/homes/fog' } }
        let(:solo) do
          { 'id' => 'ot2', 'type' => 'solo', 'home' => '/homes/fog' }
        end

        it('is a solo of its own home') { expect(renamed['fog']).to eq(solo) }
      end

      context 'when the dude is removed' do
        let(:names) { { 'elm' => 'elm1' } }
        let(:elm) { { 'id' => 'e1', 'parent' => 'otter', 'removed' => true } }

        it('keeps him removed') { expect(renamed['elm1']).to eq(elm) }
        it('drops his old name') { expect(renamed).not_to have_key('elm') }
      end

      context 'when a removed dude has a live fork' do
        let(:names) { { 'elm' => 'elm1', 'elm ⑂ dew' => 'elm1 ⑂ dew' } }
        let(:dudes) do
          {
            'elm' => { 'id' => 'e1', 'removed' => true },
            'elm ⑂ dew' => {
              'id' => 'd1', 'parent' => 'elm', 'fork' => 'dew'
            }
          }
        end
        let(:rows) do
          {
            'elm1' => { 'id' => 'e1', 'removed' => true },
            'elm1 ⑂ dew' => {
              'id' => 'd1', 'parent' => 'elm1', 'fork' => 'dew'
            }
          }
        end

        it('keeps the fork with him') { expect(renamed).to eq(rows) }
      end

      context 'when a removed walter has a live fork' do
        let(:names) do
          { 'walter' => 'walter1', 'walter ⑂ dew' => 'walter1 ⑂ dew' }
        end
        let(:dudes) do
          {
            'walter' => {
              'id' => 'old', 'removed' => true, 'type' => 'solo'
            },
            'walter ⑂ dew' => {
              'id' => 'd1',
              'type' => 'core',
              'parent' => 'walter',
              'dom' => nil
            }
          }
        end
        let(:walter_rows) do
          {
            'walter1' => {
              'id' => 'old', 'removed' => true, 'type' => 'solo'
            },
            'walter1 ⑂ dew' => {
              'id' => 'd1',
              'type' => 'core',
              'parent' => 'walter1',
              'dom' => nil
            }
          }
        end

        it('gives the fork to walter1') { expect(renamed).to eq(walter_rows) }
      end

      context 'when a row is only an id' do
        let(:names) { { 'oak' => 'bark' } }

        it('gives it the new name') do
          expect(renamed['bark']).to eq('id' => 'o1')
        end
        it('drops the old name') { expect(renamed).not_to have_key('oak') }
      end

      context 'when a migo is renamed' do
        let(:names) { { 'oak' => 'bark' } }
        let(:dudes) do
          {
            'otter' => { 'id' => 'ot1', 'migos' => %w[oak fig] },
            'oak' => { 'id' => 'o1' }
          }
        end

        it('renames the migo in the list') do
          expect(renamed['otter']['migos']).to eq(%w[bark fig])
        end
      end

      context 'when the fork has no row' do
        let(:names) { { 'otter ⑂ ghost' => 'wren ⑂ ghost' } }
        let(:homes) { {} }

        it('changes nothing') { expect(JSON.generate(data)).to eq(old) }
      end

      context 'when the rename goes there and back' do
        let(:back) { { 'wren' => 'otter', 'wren ⑂ dew' => 'otter ⑂ dew' } }
        let(:back_homes) { { '/homes/new' => '/homes/old' } }

        before { described_class.new(back, back_homes, {}).call(data) }

        it('gives the roster as it was') do
          expect(JSON.generate(data)).to eq(old)
        end
      end
    end
  end
end
