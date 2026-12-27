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

  def exit_status
    yield
  rescue SystemExit => error
    error.status
  end

  describe '#listed?' do
    context 'when nags is a filter' do
      it('is listed') { expect(sut.listed?).to be true }
    end

    context 'when nags is only taken out' do
      let(:words) { %w[ls -nags] }

      it('is not listed') { expect(sut.listed?).to be false }
    end

    context 'when color is a filter' do
      let(:words) { %w[ls color] }

      it('is not listed') { expect(sut.listed?).to be false }
    end

    context 'when off is given to color' do
      let(:words) { %w[ls color off] }

      it('is not listed') { expect(sut.listed?).to be false }
    end
  end

  describe '#list' do
    context 'when nags is a filter' do
      let(:screen) { "1  bay.reed  1h  stuck\n" }

      before { mock(nags).call([nag_row]) { ['1  bay.reed  1h  stuck'] } }

      it('prints the nags') { expect { sut.list }.to output(screen).to_stdout }
    end

    context 'when nags is the only filter' do
      let(:words) { %w[nags] }
      let(:blocks) { [] }
      let(:screen) { "1  bay.reed\n2  moss.pike\n" }

      before do
        mock(nags).call([nag_row, other_nag]) {
          ['1  bay.reed', '2  moss.pike']
        }
      end

      it('prints every nag') { expect { sut.list }.to output(screen).to_stdout }
    end

    context 'when a dude is removed and nags is the only filter' do
      let(:words) { %w[nags] }
      let(:blocks) { [] }
      let(:screen) { "1  bay.reed\n" }

      before do
        stub(registry).removed { ['moss.pike'] }
        mock(nags).call([nag_row]) { ['1  bay.reed'] }
      end

      it('prints kept nags') { expect { sut.list }.to output(screen).to_stdout }
    end

    context 'when a dude is removed and loops is the only filter' do
      let(:words) { %w[loops] }
      let(:blocks) { [] }
      let(:screen) { "1  moss.pike\n" }

      before do
        stub(registry).removed { ['bay.reed'] }
        mock(loops).call([other_loop]) { ['1  moss.pike'] }
      end

      it('prints kept loop') { expect { sut.list }.to output(screen).to_stdout }
    end

    context 'when loops comes after nags' do
      let(:words) { %w[nags dom bay loops] }
      let(:screen) { "1  bay.reed  Every hour  beat\n" }

      before do
        mock(loops).call([loop_row]) { ['1  bay.reed  Every hour  beat'] }
      end

      it('prints loops') { expect { sut.list }.to output(screen).to_stdout }
    end
  end

  describe '#off' do
    context 'when nags is the list' do
      let(:words) { %w[dom bay nags off] }

      before { mock(nags).clear([nag_row], [1]) { true } }

      it('clears every nag of the set') { sut.off }
    end

    context 'when nags is cleared' do
      let(:words) { %w[dom bay nags off] }

      it('does not exit') { sut.off }
    end

    context 'when a dude is removed and nags is the list' do
      let(:words) { %w[nags off] }

      before do
        stub(registry).removed { ['moss.pike'] }
        mock(nags).clear([nag_row], [1]) { true }
      end

      it('clears the nags of the dudes that are not removed') { sut.off }
    end

    context 'when loops is the last list word' do
      let(:words) { %w[nags loops off] }

      before { mock(loops).clear([loop_row], [1]) { true } }

      it('clears every loop of the set') { sut.off }
    end

    context 'when a loop is not cleared' do
      let(:words) { %w[nags loops off] }

      before { stub(loops).clear { false } }

      it('exits 1') { expect(exit_status { sut.off }).to eq(1) }
    end
  end

  describe 'off and rm take exactly what ls shows' do
    let(:agents) { Object.new }
    let(:words) { %w[nags] }
    let(:blocks) { [] }
    let(:both) { "1  bay.reed\n2  moss.pike\n" }
    let(:moss) { "1  moss.pike\n" }
    let(:new_session) {
      [{ 'name' => 'bay.reed', 'sessionId' => 'new', 'state' => 'running' }]
    }
    let(:old_session) {
      [{ 'name' => 'bay.reed', 'sessionId' => 'old', 'state' => 'running' }]
    }

    before do
      stub(Dude::Loops::Agents).new { agents }
      stub(registry).removed { ['bay.reed'] }
      stub(registry).removed_rows { { 'bay.reed' => { 'id' => 'old' } } }
    end

    context 'when a new session holds the removed name and nags are listed' do
      before do
        stub(agents).rows { new_session }
        mock(nags).call([nag_row, other_nag]) {
          ['1  bay.reed', '2  moss.pike']
        }
      end

      it('lists both nags') { expect { sut.list }.to output(both).to_stdout }
    end

    context 'when a new session holds the removed name and off clears' do
      before do
        stub(agents).rows { new_session }
        mock(nags).clear([nag_row, other_nag], [1, 2]) { true }
      end

      it('clears both nags with off') { sut.off }
    end

    context 'when a new session holds the removed name and rm clears' do
      before do
        stub(agents).rows { new_session }
        mock(nags).clear([nag_row, other_nag], [1, 2]) { true }
      end

      it('clears both nags with rm') { sut.rm([1, 2]) }
    end

    context 'when the old session still lives and nags are listed' do
      before do
        stub(agents).rows { old_session }
        mock(nags).call([other_nag]) { ['1  moss.pike'] }
      end

      it('lists other nag') { expect { sut.list }.to output(moss).to_stdout }
    end

    context 'when the old session still lives and off clears' do
      before do
        stub(agents).rows { old_session }
        mock(nags).clear([other_nag], [1]) { true }
      end

      it('clears only the other nag with off') { sut.off }
    end

    context 'when the old session still lives and rm clears' do
      before do
        stub(agents).rows { old_session }
        mock(nags).clear([other_nag], [1]) { true }
      end

      it('clears only the other nag with rm') { sut.rm([1]) }
    end
  end

  describe '#rm' do
    context 'when numbers are given to nags' do
      let(:words) { %w[dom bay nags rm 1] }

      before { mock(nags).clear([nag_row], [1]) { true } }

      it('clears the numbered nags') { sut.rm([1]) }
    end

    context 'when a dude is removed and a nag number is given' do
      let(:words) { %w[nags rm 1] }

      before do
        stub(registry).removed { ['bay.reed'] }
        mock(nags).clear([other_nag], [1]) { true }
      end

      it('numbers the nags of the dudes that are not removed') { sut.rm([1]) }
    end

    context 'when a nag number is not cleared' do
      let(:words) { %w[dom bay nags rm 9] }

      before { stub(nags).clear { false } }

      it('exits 1') { expect(exit_status { sut.rm([9]) }).to eq(1) }
    end

    context 'when numbers are given to loops' do
      let(:words) { %w[dom bay loops rm 1] }

      before { mock(loops).clear([loop_row], [1]) { true } }

      it('clears the numbered loops') { sut.rm([1]) }
    end

    context 'when a wrong word is given to loops' do
      let(:words) { %w[dom bay loops rm nope] }

      before { stub(loops).clear { false } }

      it('exits 1') { expect(exit_status { sut.rm(['nope']) }).to eq(1) }
    end
  end
end
