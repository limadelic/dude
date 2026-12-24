require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/show_command'
require_relative '../../lib/dude/helpers/doms_command'
require_relative '../../lib/dude/helpers/check_view'
require_relative '../../lib/dude/helpers/don_view'

describe Dude::Helpers::ShowCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[silos] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:lists) { Object.new }

  before do
    stub(Dude::Helpers::Selection)
      .new(words, registry, renderer: Dude::Silo::List) { selection }
    stub(selection).call
    stub(Dude::Helpers::ListCommand).new(words, registry) { lists }
    stub(lists).listed? { false }
  end

  describe '#call' do
    context 'when the silos are listed' do
      it 'gives the selection the silo list as its renderer' do
        mock(Dude::Helpers::Selection)
          .new(words, registry, renderer: Dude::Silo::List) { selection }
        sut.call
      end
    end

    context 'when filters only narrow the silos' do
      let(:words) { %w[dom fig forks] }

      it 'lists the silos of the set' do
        mock(selection).call
        sut.call
      end
    end

    context 'when color is a filter of the silos' do
      let(:words) { %w[idols color] }

      it 'lists the colored silos' do
        mock(selection).call
        sut.call
      end
    end

    context 'when color is taken out of the silos' do
      let(:words) { %w[silos -color] }

      it 'lists the silos without color' do
        mock(selection).call
        sut.call
      end
    end

    context 'when a minus filter is the only word' do
      let(:words) { %w[-forks] }

      it 'lists the silos of the set' do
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

    context 'when silo NAME is the only filter' do
      let(:words) { %w[silo fig.finch] }
      let(:view) { Object.new }

      before do
        stub(Dude::Helpers::CheckView).new(words, registry) { view }
      end

      it 'calls the check of the silo' do
        mock(view).call
        sut.call
      end
    end

    context 'when doms is the only filter' do
      let(:words) { %w[doms] }
      let(:view) { Object.new }

      before do
        stub(Dude::Helpers::DomsCommand).new(words, registry) { view }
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
        stub(Dude::Helpers::DomsCommand).new(words, registry) { view }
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
        stub(Dude::Helpers::DonView).new(words, registry) { view }
      end

      it 'calls the don of the dom' do
        mock(view).call
        sut.call
      end
    end
  end
end
