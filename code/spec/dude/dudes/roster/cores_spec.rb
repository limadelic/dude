require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/cores'

describe Dude::Dudes::Roster::Cores do
  include RR::DSL

  let(:locals) { Object.new }
  let(:dew) { { 'otter ⑂ dew' => { 'parent' => 'otter' } } }
  let(:old) { dew }
  let(:new) { dew }
  let(:names) { ['otter ⑂ dew'] }
  let(:data) { { 'silos' => old, 'doms' => {} } }
  let(:regenerated) { [] }

  before do
    stub(locals).new { |*call| local(call) }
    described_class.new(locals).follow(data, 'silos', names) do
      data['silos'] = new
    end
  end

  def local(call)
    Object.new.tap { |local| stub(local).call { regenerated << call } }
  end

  context 'when a fork keeps its core' do
    it('regenerates it once') { expect(regenerated).to eq([['otter', new]]) }
  end

  context 'when a fork is added' do
    let(:old) { {} }

    it('regenerates its core') { expect(regenerated).to eq([['otter', new]]) }
  end

  context 'when a fork is renamed alone' do
    let(:new) { { 'wren ⑂ dew' => { 'parent' => 'otter' } } }

    it('regenerates its core') { expect(regenerated).to eq([['otter', new]]) }
  end

  context 'when a fork changes its core' do
    let(:new) { { 'wren ⑂ dew' => { 'parent' => 'wren' } } }
    let(:names) { ['otter ⑂ dew', 'wren ⑂ dew'] }

    it 'regenerates the old and the new core' do
      expect(regenerated).to eq([['otter', new], ['wren', new]])
    end
  end

  context 'when the row has no core' do
    let(:old) { { 'oak' => { 'id' => 'o1' } } }
    let(:new) { old }
    let(:names) { ['oak'] }

    it('regenerates nothing') { expect(regenerated).to eq([]) }
  end

  context 'when no name is given' do
    let(:names) { [] }

    it('regenerates nothing') { expect(regenerated).to eq([]) }
  end
end
