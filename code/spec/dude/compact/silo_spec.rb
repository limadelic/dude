require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/silo'

describe Dude::Compact::Silo do
  include RR::DSL

  let(:sut) { described_class.new(silo, override) }
  let(:override) { nil }
  let(:silo) { 'frumble' }
  let(:cwd) { '/proj' }
  let(:local) { '/proj/CLAUDE.local.md' }
  let(:block) { 'Your local: /proj/CLAUDE.local.md.' }
  let(:row) { { 'name' => silo, 'sessionId' => 'zorb-session', 'cwd' => cwd } }
  let(:agents) { Object.new }
  let(:transcript) { Object.new }
  let(:riley) { Object.new }
  let(:resolver) { Object.new }
  let(:compact) { Object.new }
  let(:ask) { Object.new }
  let(:clean) { Object.new }
  let(:path) { '/zorb/zorb-session.jsonl' }
  let(:rows) { ['riley: ship the parser', 'header', 'Nov 18 7:33 PM blorp'] }

  before do
    stub(Dude::Compact::Agents).new(silo) { agents }
    stub(agents).find { row }
    stub(Dude::Compact::Transcript).new('zorb-session') { transcript }
    stub(transcript).asks { [ask] }
    stub(transcript).find { path }
    stub(Dude::Local::Resolver).new({ 'session_id' => 'zorb-session', 'cwd' => cwd }, anything) { resolver }
    stub(resolver).path { local }
    stub(Dude::Compact::Clean).new('/zorb/zorb-session.clean.json', local, anything) { clean }
    stub(Dude::Compact::Riley).new(local) { riley }
    stub(riley).line { 'riley: ship the parser' }
    stub(Dude::Compact).block('zorb-session', cwd) { block }
    stub(Dude::Compact).new(riley, [ask], clean, local, block) { compact }
    stub(compact).call { rows }
  end

  describe '#call' do
    before do
      dont_allow(File).write
      dont_allow(IO).write
      dont_allow(File).open
    end

    it 'returns the compact of the silo' do
      expect(sut.call).to eq(rows)
    end

    it 'never writes a file' do
      sut.call
    end

    context 'when a local is given' do
      let(:override) { '/zorb/local.md' }
      let(:local) { override }

      before do
        dont_allow(Dude::Local::Resolver).new
      end

      it 'cleans with the given local' do
        mock(Dude::Compact::Clean).new('/zorb/zorb-session.clean.json', override, anything) { clean }
        sut.call
      end
    end

    context 'when the silo is a fork' do
      let(:silo) { 'frumble ⑂ zim' }

      it 'returns the compact of the fork' do
        expect(sut.call).to eq(rows)
      end
    end
  end
end
