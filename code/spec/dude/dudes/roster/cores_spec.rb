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

  after do
    described_class.new(locals).follow(data, 'silos', names) do
      data['silos'] = new
    end
  end

  context 'when a fork keeps its core' do
    it('regenerates it once') { mock(locals).new('otter', new).mock!.call }
  end

  context 'when a fork is added' do
    let(:old) { {} }

    it('regenerates its core') { mock(locals).new('otter', new).mock!.call }
  end

  context 'when a fork is renamed alone' do
    let(:new) { { 'wren ⑂ dew' => { 'parent' => 'otter' } } }

    it('regenerates its core') { mock(locals).new('otter', new).mock!.call }
  end

  context 'when a fork changes its core' do
    let(:new) { { 'wren ⑂ dew' => { 'parent' => 'wren' } } }
    let(:names) { ['otter ⑂ dew', 'wren ⑂ dew'] }

    before { mock(locals).new('otter', new) { mock!.call.subject }.ordered }

    it 'regenerates the old core, then the new one' do
      mock(locals).new('wren', new) { mock!.call.subject }.ordered
    end
  end

  context 'when the row has no core' do
    let(:old) { { 'oak' => { 'id' => 'o1' } } }
    let(:new) { old }
    let(:names) { ['oak'] }

    it('regenerates nothing') { dont_allow(locals).new }
  end

  context 'when no name is given' do
    let(:names) { [] }

    it('regenerates nothing') { dont_allow(locals).new }
  end
end
