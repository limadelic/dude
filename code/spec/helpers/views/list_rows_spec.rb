require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/views/list_rows'

describe Dude::Helpers::Views::ListRows do
  include RR::DSL

  let(:sut) { described_class.new(words, registry, sources, kind) }
  let(:words) { %w[dom bay nags] }
  let(:kind) { 'nags' }
  let(:registry) { Object.new }
  let(:nags) { Object.new }
  let(:loops) { Object.new }
  let(:sources) { { 'nags' => nags, 'loops' => loops } }
  let(:selection) { Object.new }
  let(:known) { Object.new }
  let(:nag_row) { ['bay.reed', '1h', 'stuck', '/fixture/a/state.json', false] }
  let(:other_nag) {
    ['moss.pike', '2d', 'login', '/fixture/b/state.json', false]
  }
  let(:loop_row) { ['bay.reed', 'Every hour', 'beat', 'c7e638ea', 'sess'] }
  let(:every) { [nag_row, other_nag] }
  let(:blocks) { [['🌊 bay', [['bay.reed', '  bay.reed']]]] }

  before do
    stub(nags).rows { [nag_row, other_nag] }
    stub(loops).rows { [loop_row] }
    mock(Dude::Dudes::Lists::Known).new(registry) { known }
    stub(known).hidden { [] }
  end

  describe '#call' do
    context 'when nags is the only term' do
      let(:words) { %w[nags] }

      before { dont_allow(Dude::Helpers::Selection).new }

      it('lists every row of the source') { expect(sut.call).to eq(every) }
    end

    context 'when a dude is removed and nags is the only term' do
      let(:words) { %w[nags] }

      before do
        stub(known).hidden { ['moss.pike'] }
        dont_allow(Dude::Helpers::Selection).new
      end

      it('takes out the removed dude') { expect(sut.call).to eq([nag_row]) }
    end

    context 'when there is more than one term' do
      before do
        mock(Dude::Helpers::Selection).new(words, registry, sources) do
          selection
        end
        stub(selection).blocks { blocks }
      end

      it('lists the rows of the set') { expect(sut.call).to eq([nag_row]) }

      context 'when the dude of the set is removed' do
        before { stub(known).hidden { ['bay.reed'] } }

        it('drops a removed dude of the set') { expect(sut.call).to eq([]) }
      end
    end

    context 'when loops is the kind of a set' do
      let(:kind) { 'loops' }
      let(:words) { %w[dom bay loops] }

      before do
        mock(Dude::Helpers::Selection).new(words, registry, sources) do
          selection
        end
        stub(selection).blocks { blocks }
      end

      it('lists the loops of the set') { expect(sut.call).to eq([loop_row]) }
    end
  end
end
