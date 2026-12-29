require_relative '../../lib/ship'

class Ship
  describe Builds do
    let(:sut) { described_class.new('builds.txt') }
    let(:here) { true }
    let(:rows) { ['1 aaa', '2 bbb'] }

    before do
      stub(Dude::Files).exist?('builds.txt') { here }
      stub(Dude::Files).readlines('builds.txt', chomp: true) { rows }
    end

    describe '#number' do
      it('is the next number of a new sha') do
        expect(sut.number('ccc')).to eq 3
      end

      it('is the number a sha has') { expect(sut.number('bbb')).to eq '2' }

      context 'with no file' do
        let(:here) { false }

        it('is 1') { expect(sut.number('ccc')).to eq 1 }
      end
    end

    describe '#record' do
      context 'with a new sha' do
        before { mock(Dude::Files).write('builds.txt', "3 ccc\n", mode: 'a') }

        it('appends it with its number') { sut.record('ccc', 3) }
      end

      context 'with the given number' do
        before { mock(Dude::Files).write('builds.txt', "7 ccc\n", mode: 'a') }

        it('writes the given number over the rows') { sut.record('ccc', 7) }
      end

      context 'with a known sha' do
        before { dont_allow(Dude::Files).write }

        it('writes nothing') { sut.record('bbb', 3) }
      end
    end

    describe 'the default files' do
      let(:plain) { described_class.new('builds.txt') }

      before do
        stub(Dude::Files).exist?('builds.txt') { true }
        stub(Dude::Files).readlines('builds.txt', chomp: true) { ['1 aaa'] }
      end

      it('reads File') { expect(plain.number('ccc')).to eq 2 }
    end
  end
end
