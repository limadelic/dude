require_relative '../../spec_helper'
require_relative '../../../lib/dude/loops/nag_remove'

describe Dude::Loops::NagRemove do
  include RR::DSL

  let(:path) { '/fixture/home/.claude/jobs/a1b2c3d4/state.json' }
  let(:other) { '/fixture/home/.claude/jobs/b2c3d4e5/state.json' }
  let(:rows) {
    [['sonos', '1h', 'stuck', path], ['alpha', '2d', 'waits', other]]
  }
  let(:state) {
    {
      'sessionId' => 'a1b2c3d4-x', 'state' => 'blocked', 'tempo' => 'blocked',
      'detail' => 'stuck', 'name' => 'sonos'
    }
  }
  let(:files) {
    { path => JSON.generate(state), other => JSON.generate(state) }
  }
  let(:written) { {} }
  let(:sut) { described_class.new(rows) }

  before do
    stub(File).read { |file| files.fetch(file) }
    stub(File).write { |file, text| written[file] = text }
  end

  describe 'rm 1' do
    it 'sets the job to done and idle with no detail' do
      sut.call([1])
      expect(JSON.parse(written[path]))
        .to include(
          'state' => 'done',
          'tempo' => 'idle', 'detail' => ''
        )
    end

    it 'keeps the other keys' do
      sut.call([1])
      expect(JSON.parse(written[path]))
        .to include(
          'sessionId' => 'a1b2c3d4-x',
          'name' => 'sonos'
        )
    end
  end

  describe 'rm 1 2' do
    it 'writes every chosen job' do
      sut.call([1, 2])
      expect(written.keys).to eq([path, other])
    end
  end

  describe 'rm 1 9' do
    it 'raises and writes nothing' do
      error = 'nags error: no nag 9'
      expect { sut.call([1, 9]) }.to raise_error(described_class::Error, error)
      expect(written).to eq({})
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

    it 'prints the attach line and writes nothing for it' do
      expect(sut.call([1])).to eq(attach)
      expect(written).to eq({})
    end

    it 'still clears the other chosen rows with exit 0' do
      expect(sut.call([1, 2])).to eq(attach)
      expect(written.keys).to eq([other])
    end
  end

  describe 'rm 0' do
    it 'raises and writes nothing' do
      error = 'nags error: no nag 0'
      expect { sut.call([0]) }.to raise_error(described_class::Error, error)
      expect(written).to eq({})
    end
  end
end
