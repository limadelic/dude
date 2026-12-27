require_relative '../../spec_helper'
require_relative '../../../lib/dude/loops/nag_remove'

describe Dude::Loops::NagRemove do
  include RR::DSL

  let(:path) { '/fixture/home/.claude/jobs/a1b2c3d4/state.json' }
  let(:other) { '/fixture/home/.claude/jobs/b2c3d4e5/state.json' }
  let(:session) { 'a1b2c3d4-x' }
  let(:rows) {
    [['sonos', '1h', 'stuck', path], ['alpha', '2d', 'waits', other]]
  }
  let(:state) {
    {
      'sessionId' => session, 'state' => 'blocked', 'tempo' => 'blocked',
      'detail' => 'stuck', 'name' => 'sonos'
    }
  }
  let(:files) {
    { path => JSON.generate(state), other => JSON.generate(state) }
  }
  let(:written) { {} }
  let(:saved) { JSON.parse(written[path]) }
  let(:error) { described_class::Error }
  let(:sut) { described_class.new(rows) }

  before do
    stub(File).read { |file| files.fetch(file) }
    stub(File).write { |file, text| written[file] = text }
  end

  describe 'rm 1' do
    before { sut.call([1]) }

    it('sets the state to done') { expect(saved['state']).to eq('done') }
    it('sets the tempo to idle') { expect(saved['tempo']).to eq('idle') }
    it('clears the detail') { expect(saved['detail']).to eq('') }
    it('keeps the session id') { expect(saved['sessionId']).to eq(session) }
    it('keeps the name') { expect(saved['name']).to eq('sonos') }
  end

  describe 'rm 1 2' do
    before { sut.call([1, 2]) }

    it('writes every chosen job') { expect(written.keys).to eq([path, other]) }
  end

  describe 'rm 2 1' do
    before { sut.call([2, 1]) }

    it('keeps the order given') { expect(written.keys).to eq([other, path]) }
  end

  describe 'no such nag' do
    let(:go) { sut.call(numbers) }

    before { dont_allow(File).write }

    context 'past the last row' do
      let(:numbers) { [1, 9] }
      let(:text) { 'nags error: no nag 9' }

      it('raises for nag 9') { expect { go }.to raise_error(error, text) }
    end

    context 'at zero' do
      let(:numbers) { [0] }
      let(:text) { 'nags error: no nag 0' }

      it('raises for nag 0') { expect { go }.to raise_error(error, text) }
    end

    context 'not a number' do
      let(:numbers) { ['x'] }
      let(:text) { 'nags error: no nag x' }

      it('raises for nag x') { expect { go }.to raise_error(error, text) }
    end

    context 'negative' do
      let(:numbers) { [-1] }
      let(:text) { 'nags error: no nag -1' }

      it('raises for nag -1') { expect { go }.to raise_error(error, text) }
    end
  end

  describe 'rm on a session waiting on a prompt (nag ⑂ plum)' do
    let(:rows) {
      [
        [
          'nag ⑂ plum', '1h', 'permission prompt: approve Bash: ls',
          path, true
        ],
        ['alpha', '2d', 'waits', other, false]
      ]
    }
    let(:attach) { ['nags: 1 waits on a prompt, attach to answer'] }
    let(:one) { sut.call([1]) }
    let(:two) { sut.call([1, 2]) }
    let(:twice) { sut.call([1, 1]) }

    before { dont_allow(File).write(path, anything) }

    it('prints the attach line, writes nothing') { expect(one).to eq(attach) }
    it('prints the attach line for two rows') { expect(two).to eq(attach) }
    it('prints a line for each repeat') { expect(twice).to eq(attach * 2) }

    describe 'rm 1 2' do
      before { two }

      it('clears the other row') { expect(written.keys).to eq([other]) }
    end
  end
end
