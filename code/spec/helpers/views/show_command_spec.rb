require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/views/show_command'
require_relative '../../../lib/dude/helpers/views/doms_command'
require_relative '../../../lib/dude/helpers/views/check_view'
require_relative '../../../lib/dude/helpers/views/don_view'

describe Dude::Helpers::Views::ShowCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[ls] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:lists) { Object.new }
  let(:rows) { ['eli'] }

  before do
    stub(Dude::Helpers::Selection)
      .new(words, registry, renderer: Dude::Dudes::Lists::List) { selection }
    stub(selection).call { rows }
    stub(Dude::Helpers::Views::ListCommand).new(words, registry) { lists }
    stub(lists).listed? { false }
  end

  describe '#call' do
    context 'when the dudes are listed' do
      it 'gives the selection the dude list as its renderer' do
        mock(Dude::Helpers::Selection)
          .new(words, registry, renderer: Dude::Dudes::Lists::List) { selection }
        sut.call
      end
    end

    context 'when filters only narrow the dudes' do
      let(:words) { %w[dom fig forks] }

      it 'lists the dudes of the set' do
        mock(selection).call
        sut.call
      end
    end

    context 'when color is a filter of the dudes' do
      let(:words) { %w[idols color] }

      it 'lists the colored dudes' do
        mock(selection).call
        sut.call
      end
    end

    context 'when color is taken out of the dudes' do
      let(:words) { %w[ls -color] }

      it 'lists the dudes without color' do
        mock(selection).call
        sut.call
      end
    end

    context 'when a minus filter is the only word' do
      let(:words) { %w[-forks] }

      it 'lists the dudes of the set' do
        mock(selection).call
        sut.call
      end
    end

    context 'when a nags or loops list is in the sentence' do
      let(:words) { %w[dom bay nags] }

      before { stub(lists).listed? { true } }

      it 'lists the rows of the list command' do
        mock(lists).list
        sut.call
      end
    end

    context 'when dude NAME is the only filter' do
      let(:words) { %w[@ fig.finch] }
      let(:view) { Object.new }

      before do
        stub(Dude::Helpers::Views::CheckView).new(words, registry) { view }
      end

      it 'calls the check of the dude' do
        mock(view).call
        sut.call
      end
    end

    context 'when doms is the only filter' do
      let(:words) { %w[doms] }
      let(:view) { Object.new }

      before do
        stub(Dude::Helpers::Views::DomsCommand).new(words, registry) { view }
      end

      it 'calls the doms view' do
        mock(view).call
        sut.call
      end
    end

    context 'when doms is with a nags list' do
      let(:words) { %w[doms nags] }
      let(:view) { Object.new }

      before do
        stub(lists).listed? { true }
        stub(Dude::Helpers::Views::DomsCommand).new(words, registry) { view }
      end

      it 'calls the doms view before the list' do
        mock(view).call
        sut.call
      end
    end

    context 'when don NAME is the only filter' do
      let(:words) { %w[don alpha] }
      let(:view) { Object.new }

      before do
        stub(Dude::Helpers::Views::DonView).new(words, registry) { view }
      end

      it 'calls the don of the dom' do
        mock(view).call
        sut.call
      end
    end

    context 'when a don is followed by another filter' do
      let(:words) { %w[don alpha forks] }
      let(:view) { Object.new }

      before do
        stub(Dude::Helpers::Views::DonView).new(words, registry) { view }
        mock(selection).call
      end

      it('lists the dudes, not the don') { sut.call }
    end

    context 'when a minus filter takes out a don' do
      let(:words) { %w[-don alpha] }
      let(:view) { Object.new }

      before do
        stub(Dude::Helpers::Views::DonView).new(words, registry) { view }
        mock(selection).call
      end

      it('lists the dudes, not the don') { sut.call }
    end

    it('gives back the rows of the selection') { expect(sut.call).to eq(rows) }
  end

  describe 'the shapes' do
    it('has no shapes, so list is no verb') do
      expect(described_class::SHAPES).to eq([])
    end
  end
end
