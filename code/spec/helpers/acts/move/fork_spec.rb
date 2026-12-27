require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/family'

describe Dude::Helpers::Acts::Family do
  include RR::DSL

  let(:sut) { described_class.new('plum', registry, mover, out) }
  let(:registry) { Object.new }
  let(:mover) { Object.new }
  let(:out) { StringIO.new }
  let(:moves) { [] }
  let(:reed) { Dude::Helpers::MoveTarget.new('reed', 'r1', 'fig') }
  let(:crow) { Dude::Helpers::MoveTarget.new('crow', 'c1', 'fig') }
  let(:set) { [reed] }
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
    stub(mover).move { |dude| moves << dude.name }
    set.each { |dude| sut.move(dude) }
  end

  describe 'a parent with a fork in its dom' do
    it('prints a line for each') { expect(out.string).to eq(lines) }

    it 'moves the fork with the parent and leaves a fork of another dom' do
      expect(moves).to eq(%w[reed crow])
    end
  end

  describe 'a parent with a removed fork' do
    let(:roster) { super().tap { |rows| rows['crow']['removed'] = true } }

    it('prints a line for each') { expect(out.string).to eq(lines) }

    it('moves the fork too') { expect(moves).to eq(%w[reed crow]) }
  end

  describe 'a parent with a fork that has no dom' do
    let(:tern) { { 'id' => 't1', 'parent' => 'reed', 'fork' => 'tern' } }
    let(:roster) { super().merge('tern' => tern) }

    it 'prints a line for the fork' do
      expect(out.string).to match(/^moved tern/)
    end

    it('moves the fork too') { expect(moves.last).to eq('tern') }
  end

  describe 'a parent and its fork in one set' do
    let(:set) { [reed, crow] }

    it('prints one line for each') { expect(out.string).to eq(lines) }

    it('moves the fork once') { expect(moves).to eq(%w[reed crow]) }
  end

  describe 'a parent and its fork after a rename' do
    let(:set) { [Dude::Helpers::MoveTarget.new('pine', 'r1', 'fig')] }
    let(:fork) { 'pine ⑂ dew' }
    let(:roster) do
      {
        'pine' => { 'id' => 'r1', 'dom' => 'fig' },
        fork => { 'id' => 'd1', 'dom' => 'fig', 'parent' => 'pine' }
      }
    end

    it('moves the fork by its new name') { expect(moves).to eq(['pine', fork]) }
  end

  describe 'a fork that is its own parent' do
    let(:roster) do
      { 'reed' => { 'id' => 'r1', 'dom' => 'fig', 'parent' => 'reed' } }
    end

    it 'prints a line for it' do
      expect(out.string).to match(/\Amoved reed.*\n\z/)
    end

    it('moves it once') { expect(moves).to eq(['reed']) }
  end
end
