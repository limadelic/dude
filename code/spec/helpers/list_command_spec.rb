require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/list_command'

describe Dude::Helpers::ListCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[dom bay nags] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:nags) { Object.new }
  let(:loops) { Object.new }
  let(:remover) { Object.new }
  let(:nag_row) { ['bay.reed', '1h', 'stuck', '/fixture/a/state.json', false] }
  let(:other_nag) {
    ['moss.pike', '2d', 'login', '/fixture/b/state.json', false]
  }
  let(:loop_row) { ['bay.reed', 'Every hour', 'beat', 'c7e638ea', 'sess'] }
  let(:other_loop) { ['moss.pike', 'Every hour', 'sweep', 'd8f749fb', 'sess'] }
  let(:blocks) { [['🌊 bay', [['bay.reed', '  bay.reed']]]] }

  before do
    stub(Dude::Nags::List).new { nags }
    stub(Dude::Loops::List).new { loops }
    stub(Dude::Helpers::Selection).new { selection }
    stub(selection).blocks { blocks }
    stub(registry).removed { [] }
    stub(nags).rows { [nag_row, other_nag] }
    stub(loops).rows { [loop_row, other_loop] }
  end

  describe '#listed?' do
    context 'when nags is a filter' do
      it 'is listed' do
        expect(sut.listed?).to be true
      end
    end

    context 'when nags is only taken out' do
      let(:words) { %w[silos -nags] }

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

      it 'prints every nag, also of a silo that is gone' do
        expect { sut.list }.to output(
          "1  bay.reed\n2  moss.pike\n"
        ).to_stdout
      end
    end

    context 'when a silo is removed and nags is the only filter' do
      let(:words) { %w[nags] }
      let(:blocks) { [] }

      before do
        stub(registry).removed { ['moss.pike'] }
        mock(nags).call([nag_row]) { ['1  bay.reed'] }
      end

      it 'prints the nags of the silos that are not removed' do
        expect { sut.list }.to output("1  bay.reed\n").to_stdout
      end
    end

    context 'when a silo is removed and loops is the only filter' do
      let(:words) { %w[loops] }
      let(:blocks) { [] }

      before do
        stub(registry).removed { ['bay.reed'] }
        mock(loops).call([other_loop]) { ['1  moss.pike'] }
      end

      it 'prints the loops of the silos that are not removed' do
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

      before { stub(Dude::Nags::Remove).new([nag_row]) { remover } }

      it 'clears every nag of the set' do
        mock(remover).call([1]) { [] }
        sut.off
      end
    end

    context 'when a waiting nag is cleared' do
      let(:words) { %w[dom bay nags off] }

      before do
        stub(Dude::Nags::Remove).new([nag_row]) { remover }
        stub(remover).call([1]) {
          ['nags: 1 waits on a prompt, attach to answer']
        }
      end

      it 'prints the attach line' do
        expect { sut.off }.to output(
          "nags: 1 waits on a prompt, attach to answer\n"
        ).to_stdout
      end
    end

    context 'when a silo is removed and nags is the list' do
      let(:words) { %w[nags off] }

      before do
        stub(registry).removed { ['moss.pike'] }
        stub(Dude::Nags::Remove).new([nag_row]) { remover }
      end

      it 'clears the nags of the silos that are not removed' do
        mock(remover).call([1]) { [] }
        sut.off
      end
    end

    context 'when loops is the last list word' do
      let(:words) { %w[nags loops off] }

      before { stub(Dude::Loops::Remove).new([loop_row]) { remover } }

      it 'removes every loop of the set' do
        mock(remover).call([1]) { [true] }
        sut.off
      end

      context 'when a loop is not removed' do
        before { stub(remover).call { [false] } }

        it 'exits 1' do
          expect { sut.off }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end
      end
    end
  end

  describe '#rm' do
    context 'when numbers are given to nags' do
      let(:words) { %w[dom bay nags rm 1] }

      before { stub(Dude::Nags::Remove).new([nag_row]) { remover } }

      it 'clears the numbered nags' do
        mock(remover).call([1]) { [] }
        sut.rm([1])
      end
    end

    context 'when a silo is removed and a nag number is given' do
      let(:words) { %w[nags rm 1] }

      before do
        stub(registry).removed { ['bay.reed'] }
        stub(Dude::Nags::Remove).new([other_nag]) { remover }
      end

      it 'numbers the nags of the silos that are not removed' do
        mock(remover).call([1]) { [] }
        sut.rm([1])
      end
    end

    context 'when a nag number is not listed' do
      let(:words) { %w[dom bay nags rm 9] }

      before do
        stub(Dude::Nags::Remove).new([nag_row]) { remover }
        stub(remover).call([9]) do
          raise Dude::Nags::Remove::Error, 'nags error: no nag 9'
        end
      end

      it 'prints the error and exits 1' do
        expect do
          expect { sut.rm([9]) }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("nags error: no nag 9\n").to_stderr
      end
    end

    context 'when numbers are given to loops' do
      let(:words) { %w[dom bay loops rm 1] }

      before { stub(Dude::Loops::Remove).new([loop_row]) { remover } }

      it 'removes the numbered loops' do
        mock(remover).call([1]) { [true] }
        sut.rm([1])
      end
    end
  end
end
