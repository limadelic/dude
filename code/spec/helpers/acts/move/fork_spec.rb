require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/family'

describe Dude::Helpers::Acts::Family do
  include RR::DSL

  let(:sut) { described_class.new('plum', registry, mover, out) }
  let(:registry) { Object.new }
  let(:mover) { Object.new }
  let(:out) { StringIO.new }
  let(:reed) { Dude::Helpers::Target::MoveTarget.new('reed', 'r1', 'fig') }
  let(:crow) { Dude::Helpers::Target::MoveTarget.new('crow', 'c1', 'fig') }
  let(:set) { [reed] }
  let(:moved) { [reed, crow] }
  let(:roster) do
    {
      'reed' => { 'id' => 'r1', 'dom' => 'fig' },
      'crow' => { 'id' => 'c1', 'dom' => 'fig', 'parent' => 'reed' },
      'wren' => { 'id' => 'w1', 'dom' => 'oak', 'parent' => 'reed' }
    }
  end
  let(:doms) do
    {
      'fig' => { 'label' => '~/dom/fig🔴' },
      'plum' => { 'label' => '~/dom/plum🎳' }
    }
  end
  let(:lines) do
    "moved reed: dom/fig🔴 → dom/plum🎳\nmoved crow: dom/fig🔴 → dom/plum🎳\n"
  end

  before do
    stub(registry).roster { roster }
    stub(registry).doms { doms }
    moved.each { |dude| mock(mover).move(dude).ordered }
    set.each { |dude| sut.move(dude) }
  end

  describe 'a parent with a fork in its dom' do
    it 'moves both with a line for each and leaves a fork of another dom' do
      expect(out.string).to eq(lines)
    end
  end

  describe 'a parent with a removed fork' do
    let(:roster) { super().tap { |rows| rows['crow']['removed'] = true } }

    it('moves both with a line for each') { expect(out.string).to eq(lines) }
  end

  describe 'a parent with a fork that has no dom' do
    let(:tern) { { 'id' => 't1', 'parent' => 'reed', 'fork' => 'tern' } }
    let(:roster) { super().merge('tern' => tern) }
    let(:moved) { [reed, crow, target] }
    let(:target) { Dude::Helpers::Target::MoveTarget.new('tern', 't1', 'fig') }

    it 'moves the fork too with a line for it' do
      expect(out.string).to match(/^moved tern/)
    end
  end

  describe 'a parent and its fork in one set' do
    let(:set) { [reed, crow] }

    it('moves each once with one line') { expect(out.string).to eq(lines) }
  end

  describe 'a parent and its fork after a rename' do
    let(:pine) { Dude::Helpers::Target::MoveTarget.new('pine', 'r1', 'fig') }
    let(:dew) { Dude::Helpers::Target::MoveTarget.new(fork, 'd1', 'fig') }
    let(:set) { [pine] }
    let(:moved) { [pine, dew] }
    let(:fork) { 'pine ⑂ dew' }
    let(:roster) do
      {
        'pine' => { 'id' => 'r1', 'dom' => 'fig' },
        fork => { 'id' => 'd1', 'dom' => 'fig', 'parent' => 'pine' }
      }
    end

    it 'moves the fork by its new name' do
      expect(out.string).to match(/^moved pine ⑂ dew: /)
    end
  end

  describe 'a fork that is its own parent' do
    let(:roster) do
      { 'reed' => { 'id' => 'r1', 'dom' => 'fig', 'parent' => 'reed' } }
    end
    let(:moved) { [reed] }

    it 'moves it once with one line' do
      expect(out.string).to match(/\Amoved reed.*\n\z/)
    end
  end
end
