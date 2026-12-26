require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/views/list_command'
require_relative '../../../lib/dude/loops/nag_list'
require_relative '../../../lib/dude/loops/list'

describe Dude::Helpers::Views::ListCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[dom bay nags] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:nags) { Object.new }
  let(:loops) { Object.new }
  let(:live) { Object.new }
  let(:nag_row) { ['bay.reed', '1h', 'stuck', '/fixture/a/state.json', false] }
  let(:other_nag) {
    ['moss.pike', '2d', 'login', '/fixture/b/state.json', false]
  }
  let(:loop_row) { ['bay.reed', 'Every hour', 'beat', 'c7e638ea', 'sess'] }
  let(:other_loop) { ['moss.pike', 'Every hour', 'sweep', 'd8f749fb', 'sess'] }
  let(:blocks) { [['🌊 bay', [['bay.reed', '  bay.reed']]]] }

  before do
    stub(Dude::Loops::NagList).new { nags }
    stub(Dude::Loops::List).new { loops }
    stub(Dude::Helpers::Selection).new { selection }
    stub(selection).blocks { blocks }
    stub(registry).removed { [] }
    stub(registry).removed_rows { {} }
    stub(Dude::Loops::Agents).new { live }
    stub(live).rows('--all') { [] }
    stub(nags).rows { [nag_row, other_nag] }
    stub(nags).clear { true }
    stub(loops).rows { [loop_row, other_loop] }
    stub(loops).clear { true }
  end

  describe '#listed?' do
    context 'when nags is a filter' do
      it 'is listed' do
        expect(sut.listed?).to be true
      end
    end

    context 'when nags is only taken out' do
      let(:words) { %w[ls -nags] }

      it 'is not listed' do
        expect(sut.listed?).to be false
      end
    end

    context 'when color is a filter' do
      let(:words) { %w[ls color] }

      it 'is not listed' do
        expect(sut.listed?).to be false
      end
    end

    context 'when off is given to color' do
      let(:words) { %w[ls color off] }

      it 'is not listed' do
        expect(sut.listed?).to be false
      end
    end
  end

  describe '#list' do
    context 'when nags is a filter' do
      before do
        mock(nags).call([nag_row]) { ['1  bay.reed  1h  stuck'] }
      end

      it 'prints the numbered nags of the set' do
        expect { sut.list }.to output("1  bay.reed  1h  stuck\n").to_stdout
      end
    end

    context 'when nags is the only filter' do
      let(:words) { %w[nags] }
      let(:blocks) { [] }

      before do
        mock(nags).call([nag_row, other_nag]) {
          ['1  bay.reed', '2  moss.pike']
        }
      end

      it 'prints every nag, also of a dude that is gone' do
        expect { sut.list }.to output(
          "1  bay.reed\n2  moss.pike\n"
        ).to_stdout
      end
    end

    context 'when a dude is removed and nags is the only filter' do
      let(:words) { %w[nags] }
      let(:blocks) { [] }

      before do
        stub(registry).removed { ['moss.pike'] }
        mock(nags).call([nag_row]) { ['1  bay.reed'] }
      end

      it 'prints the nags of the dudes that are not removed' do
        expect { sut.list }.to output("1  bay.reed\n").to_stdout
      end
    end

    context 'when a dude is removed and loops is the only filter' do
      let(:words) { %w[loops] }
      let(:blocks) { [] }

      before do
        stub(registry).removed { ['bay.reed'] }
        mock(loops).call([other_loop]) { ['1  moss.pike'] }
      end

      it 'prints the loops of the dudes that are not removed' do
        expect { sut.list }.to output("1  moss.pike\n").to_stdout
      end
    end

    context 'when loops comes after nags' do
      let(:words) { %w[nags dom bay loops] }

      before do
        mock(loops).call([loop_row]) { ['1  bay.reed  Every hour  beat'] }
      end

      it 'prints the numbered loops of the set' do
        expect { sut.list }.to output(
          "1  bay.reed  Every hour  beat\n"
        ).to_stdout
      end
    end
  end

  describe '#off' do
    context 'when nags is the list' do
      let(:words) { %w[dom bay nags off] }

      it 'clears every nag of the set' do
        mock(nags).clear([nag_row], [1]) { true }
        sut.off
      end
    end

    context 'when nags is cleared' do
      let(:words) { %w[dom bay nags off] }

      it 'does not exit' do
        expect { sut.off }.not_to raise_error
      end
    end

    context 'when a dude is removed and nags is the list' do
      let(:words) { %w[nags off] }

      before { stub(registry).removed { ['moss.pike'] } }

      it 'clears the nags of the dudes that are not removed' do
        mock(nags).clear([nag_row], [1]) { true }
        sut.off
      end
    end

    context 'when loops is the last list word' do
      let(:words) { %w[nags loops off] }

      it 'clears every loop of the set' do
        mock(loops).clear([loop_row], [1]) { true }
        sut.off
      end

      context 'when a loop is not cleared' do
        before { stub(loops).clear { false } }

        it 'exits 1' do
          expect { sut.off }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end
      end
    end
  end

  describe 'off and rm take exactly what ls shows' do
    let(:agents) { Object.new }
    let(:words) { %w[nags] }
    let(:blocks) { [] }

    before do
      stub(Dude::Loops::Agents).new { agents }
      stub(registry).removed { ['bay.reed'] }
      stub(registry).removed_rows { { 'bay.reed' => { 'id' => 'old' } } }
    end

    context 'when another live session holds the removed name' do
      before do
        stub(agents).rows {
          [{ 'name' => 'bay.reed', 'sessionId' => 'new', 'state' => 'running' }]
        }
      end

      it 'lists both nags' do
        mock(nags).call([nag_row, other_nag]) {
          ['1  bay.reed', '2  moss.pike']
        }
        expect { sut.list }.to output("1  bay.reed\n2  moss.pike\n").to_stdout
      end

      it 'clears both nags with off' do
        mock(nags).clear([nag_row, other_nag], [1, 2]) { true }
        sut.off
      end

      it 'clears both nags with rm' do
        mock(nags).clear([nag_row, other_nag], [1, 2]) { true }
        sut.rm([1, 2])
      end
    end

    context 'when the removed dude own session still lives' do
      before do
        stub(agents).rows {
          [{ 'name' => 'bay.reed', 'sessionId' => 'old', 'state' => 'running' }]
        }
      end

      it 'lists only the other nag' do
        mock(nags).call([other_nag]) { ['1  moss.pike'] }
        expect { sut.list }.to output("1  moss.pike\n").to_stdout
      end

      it 'clears only the other nag with off' do
        mock(nags).clear([other_nag], [1]) { true }
        sut.off
      end

      it 'clears only the other nag with rm' do
        mock(nags).clear([other_nag], [1]) { true }
        sut.rm([1])
      end
    end
  end

  describe '#rm' do
    context 'when numbers are given to nags' do
      let(:words) { %w[dom bay nags rm 1] }

      it 'clears the numbered nags' do
        mock(nags).clear([nag_row], [1]) { true }
        sut.rm([1])
      end
    end

    context 'when a dude is removed and a nag number is given' do
      let(:words) { %w[nags rm 1] }

      before { stub(registry).removed { ['bay.reed'] } }

      it 'numbers the nags of the dudes that are not removed' do
        mock(nags).clear([other_nag], [1]) { true }
        sut.rm([1])
      end
    end

    context 'when a nag number is not cleared' do
      let(:words) { %w[dom bay nags rm 9] }

      before { stub(nags).clear { false } }

      it 'exits 1' do
        expect { sut.rm([9]) }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end
    end

    context 'when numbers are given to loops' do
      let(:words) { %w[dom bay loops rm 1] }

      it 'clears the numbered loops' do
        mock(loops).clear([loop_row], [1]) { true }
        sut.rm([1])
      end
    end

    context 'when a wrong word is given to loops' do
      let(:words) { %w[dom bay loops rm nope] }

      before { stub(loops).clear { false } }

      it 'exits 1' do
        expect { sut.rm(['nope']) }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end
    end
  end
end
