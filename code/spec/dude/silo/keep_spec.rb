require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/keep'

describe Dude::Silo::Keep do
  include RR::DSL

  let(:sut) do
    described_class.new(parentage, type, forks, silos, globs, sets, named, dom)
  end
  let(:parentage) { Object.new }
  let(:type) { nil }
  let(:forks) { false }
  let(:silos) { [] }
  let(:globs) { [] }
  let(:sets) { [] }
  let(:named) { nil }
  let(:dom) { nil }
  let(:kinds) { {} }
  let(:forked) { [] }
  let(:named_rows) { [] }

  before do
    stub(parentage).kind { |name| kinds[name] }
    stub(parentage).fork? { |name| forked.include?(name) }
    stub(parentage).named? { |name| named_rows.include?(name) }
  end

  describe '#call' do
    context 'with a type' do
      let(:type) { 'idol' }
      let(:kinds) { { 'pine.kent' => 'idol', 'oak' => 'core' } }

      it 'keeps a row of the type' do
        expect(sut.call('pine.kent', 'pine')).to be true
      end

      it 'leaves out a row of another type' do
        expect(sut.call('oak', 'oak')).to be false
      end
    end

    context 'with forks' do
      let(:forks) { true }
      let(:forked) { ['oak ⑂ sprout'] }

      it 'keeps a fork' do
        expect(sut.call('oak ⑂ sprout', 'oak')).to be true
      end

      it 'leaves out a silo that is not a fork' do
        expect(sut.call('oak', 'oak')).to be false
      end
    end

    context 'with a silo or fork name' do
      let(:silos) { ['oak ⑂ sprout'] }

      it 'keeps the row with that name' do
        expect(sut.call('oak ⑂ sprout', 'oak')).to be true
      end

      it 'leaves out a row with another name' do
        expect(sut.call('pine', 'pine')).to be false
      end
    end

    context 'with an idol, core or solo name' do
      let(:named) { 'kent' }
      let(:named_rows) { ['pine.kent'] }

      it 'keeps the row the parentage names' do
        expect(sut.call('pine.kent', 'pine')).to be true
      end

      it 'leaves out a row the parentage does not name' do
        expect(sut.call('pine.dash', 'pine')).to be false
      end
    end

    context 'with a glob' do
      let(:globs) { ['pine*'] }

      it 'keeps a row the glob matches' do
        expect(sut.call('pine.kent', 'pine')).to be true
      end

      it 'leaves out a row the glob does not match' do
        expect(sut.call('oak', 'oak')).to be false
      end
    end

    context 'with a dom' do
      let(:dom) { 'pine' }

      it 'keeps a row of that dom' do
        expect(sut.call('pine.kent', 'pine')).to be true
      end

      it 'leaves out a row of another dom' do
        expect(sut.call('oak', 'oak')).to be false
      end
    end

    context 'with a set' do
      let(:sets) { [['pine.kent']] }

      it 'keeps a row in the set' do
        expect(sut.call('pine.kent', 'pine')).to be true
      end

      it 'leaves out a row outside the set' do
        expect(sut.call('oak', 'oak')).to be false
      end
    end

    context 'with a type and a dom' do
      let(:type) { 'idol' }
      let(:dom) { 'pine' }
      let(:kinds) do
        { 'pine.kent' => 'idol', 'pine.dash' => 'core', 'oak.kent' => 'idol' }
      end

      it 'keeps a row that matches both' do
        expect(sut.call('pine.kent', 'pine')).to be true
      end

      it 'leaves out a row that matches only the type' do
        expect(sut.call('oak.kent', 'oak')).to be false
      end

      it 'leaves out a row that matches only the dom' do
        expect(sut.call('pine.dash', 'pine')).to be false
      end
    end
  end
end
