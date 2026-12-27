require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/renamer'

describe Dude::Dudes::Roster::Renamer do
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
      'fig' => { 'id' => 'f1', 'parent' => 'otter', 'home' => '/homes/fig' },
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
  let(:data) { { 'silos' => dudes, 'doms' => doms } }
  let(:renamed) { data['silos'] }
  let(:fork) { renamed['wren ⑂ dew'] }
  let(:order) { ['wren', 'wren ⑂ dew', 'fig', 'oak', 'elm'] }
  let(:elm) { { 'id' => 'e1', 'parent' => 'wren', 'removed' => true } }

  let!(:old) { JSON.generate(data) }

  before { described_class.new(names, homes).call(data) }

  it('keeps the place of each dude') { expect(renamed.keys).to eq(order) }
  it('renames the parent of a fork') { expect(fork['parent']).to eq('wren') }
  it('keeps the fork of a fork') { expect(fork['fork']).to eq('dew') }
  it('changes each same home') { expect(fork['home']).to eq('/homes/new') }
  it('keeps a removed row removed') { expect(renamed['elm']).to eq(elm) }
  it('renames the don of a dom') { expect(doms['robin']['don']).to eq('wren') }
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

    it('takes the text after the mark') { expect(fork['fork']).to eq('fog') }
  end

  context 'when the new name has no mark' do
    let(:names) { { 'otter ⑂ dew' => 'fog' } }

    it 'takes the whole name as the fork' do
      expect(renamed['fog']['fork']).to eq('fog')
    end
  end

  context 'when the dude is removed' do
    let(:names) { { 'elm' => 'elm1' } }
    let(:elm) { { 'id' => 'e1', 'parent' => 'otter', 'removed' => true } }

    it('keeps him removed') { expect(renamed['elm1']).to eq(elm) }
    it('drops his old name') { expect(renamed).not_to have_key('elm') }
  end

  context 'when a row is only an id' do
    let(:names) { { 'oak' => 'bark' } }

    it('gives it the new name') { expect(renamed['bark']).to eq('id' => 'o1') }
    it('drops the old name') { expect(renamed).not_to have_key('oak') }
  end

  context 'when the fork has no row' do
    let(:names) { { 'otter ⑂ ghost' => 'wren ⑂ ghost' } }
    let(:homes) { {} }

    it('changes nothing') { expect(JSON.generate(data)).to eq(old) }
  end
end
