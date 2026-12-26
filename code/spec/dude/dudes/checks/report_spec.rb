require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/checks/report'

describe Dude::Dudes::Checks::Report do
  include RR::DSL

  let(:sut) { described_class.new(name, roster) }
  let(:name) { 'nag' }
  let(:roster) { {} }
  let(:agents) { Object.new }
  let(:resolver) { Object.new }
  let(:rows) { [row] }
  let(:row) do
    {
      'name' => name, 'sessionId' => 'sid', 'cwd' => '/fixture/nag',
      'state' => 'working', 'pid' => 4242
    }
  end
  let(:other) do
    { 'name' => 'other', 'sessionId' => 'x', 'state' => 'idle', 'pid' => 1 }
  end
  let(:path) { '/fixture/nag/CLAUDE.local.md' }
  let(:exists) { true }
  let(:parent) { nil }
  let(:index) { {} }
  let(:text) { '' }
  let(:eli) { Object.new }
  let(:eli_argv) { Object.new }
  let(:argv) { %W[local #{path}] }
  let(:no_local) { 'no local: a session at ~ has no local by rule' }

  before do
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows { rows }
    stub(Dude::Local::Resolver).new { resolver }
    stub(resolver).path { path }
    stub(resolver).parent { parent }
    stub(resolver).indexed_key(anything) { index.keys.first }
    stub(resolver).line(anything, anything) do |key|
      Dude::Local::Index.new(text).line(key)
    end
    stub(File).exist?(anything) { false }
    stub(File).exist?(path) { exists }
    stub(Dude::Dudes::Checks::EliArgv).new(roster) { eli_argv }
    stub(eli_argv).call(name, path) { argv }
    stub(Dude::Dudes::Checks::Eli).new(argv) { eli }
    stub(eli).call { 'ok eli' }
  end

  describe 'state' do
    it 'shows the state and pid of the session' do
      expect(sut.call.first).to eq('ok state: working pid 4242')
    end

    context 'when the rows hold other names' do
      let(:rows) { [other, row] }

      it 'shows the state of the named session' do
        expect(sut.call.first).to eq('ok state: working pid 4242')
      end
    end

    context 'when the row has a status and no state' do
      let(:row) do
        {
          'name' => name, 'sessionId' => 'sid', 'status' => 'blocked',
          'pid' => 4242
        }
      end

      it 'shows the status' do
        expect(sut.call.first).to eq('ok state: blocked pid 4242')
      end
    end

    context 'when two sessions have the name' do
      let(:rows) { [row, row.merge('pid' => 5)] }

      it 'is bad with both pids' do
        expect(sut.call.first).to eq(
          'bad state: 2 sessions named nag (pids 4242, 5)'
        )
      end

      it 'is not ok' do
        expect(sut.ok?).to be false
      end
    end

    context 'when no session has the name' do
      let(:rows) { [] }
      let(:parked) { Object.new }

      before do
        stub(Dude::Dudes::Sleep::Parked).new { parked }
        stub(parked).read { parked_rows }
      end

      context 'when the parked store has no row for it' do
        let(:parked_rows) { {} }

        it 'is bad' do
          expect(sut.call.first).to eq('bad state: no session named nag')
        end
      end

      context 'when the parked store has a row for it' do
        let(:parked_rows) { { 'nag' => { 'id' => 'n1', 'cwd' => '/x' } } }

        it 'is off' do
          expect(sut.call.first).to eq('ok state: off')
        end
      end
    end
  end

  describe 'local' do
    it 'shows the path of a local that exists' do
      expect(sut.call[1]).to eq("ok local: #{path}")
    end

    context 'when the local is missing' do
      let(:exists) { false }

      it 'shows the path as missing' do
        expect(sut.call[1]).to eq("bad local: #{path} (missing)")
      end
    end

    context 'when the resolver has no path' do
      let(:path) { nil }

      it 'shows none' do
        expect(sut.call[1]).to eq('bad local: none')
      end
    end

    context 'when the local is the home CLAUDE.local.md' do
      let(:path) { "#{Dir.home}/CLAUDE.local.md" }

      it 'shows that a session at home has no local' do
        expect(sut.call[1]).to eq(no_local)
      end
    end

    context 'when the local is a home CLAUDE.local.x.md' do
      let(:path) { "#{Dir.home}/CLAUDE.local.x.md" }

      it 'shows that a session at home has no local' do
        expect(sut.call[1]).to eq(no_local)
      end

      it 'does not stat the file' do
        dont_allow(File).exist?(path)
        sut.call
      end
    end

    context 'when the local is a home CLAUDE.local.md.bak' do
      let(:path) { "#{Dir.home}/CLAUDE.local.md.bak" }
      let(:exists) { false }

      it 'shows the path as missing' do
        expect(sut.call[1]).to eq("bad local: #{path} (missing)")
      end
    end

    context 'when a subdir local is missing' do
      let(:path) { "#{Dir.home}/nag/CLAUDE.local.md" }
      let(:exists) { false }

      it 'shows the path as missing' do
        expect(sut.call[1]).to eq("bad local: #{path} (missing)")
      end
    end
  end

  describe 'eli' do
    it 'shows ok when eli is clean' do
      expect(sut.call[2]).to eq('ok eli')
    end

    context 'when the dude is a solo' do
      let(:roster) { { 'nag' => { 'dom' => 'nag', 'type' => 'solo' } } }
      let(:argv) { %W[local gig #{path}] }

      it 'checks the local with the argv of EliArgv' do
        mock(Dude::Dudes::Checks::Eli).new(%W[local gig #{path}]) { eli }
        expect(sut.call[2]).to eq('ok eli')
      end
    end

    context 'when eli finds a hit' do
      let(:hit) { "#{path}:3 rule-x bad line\n" }

      before { stub(eli).call { hit } }

      it 'shows the lines of eli as they are' do
        expect(sut.call[2]).to eq(hit)
      end

      it 'is not ok' do
        expect(sut.ok?).to be false
      end
    end

    context 'when eli is bad' do
      before { stub(eli).call { 'bad eli: not found' } }

      it 'is not ok' do
        expect(sut.ok?).to be false
      end
    end

    context 'when the local is missing' do
      let(:exists) { false }

      it 'has no eli line' do
        expect(sut.call.size).to eq(2)
      end

      it 'does not run eli' do
        dont_allow(Dude::Dudes::Checks::Eli).new(anything)
        sut.call
      end
    end

    context 'when the session is at home' do
      let(:path) { "#{Dir.home}/CLAUDE.local.md" }

      it 'does not run eli' do
        dont_allow(Dude::Dudes::Checks::Eli).new(anything)
        sut.call
      end
    end
  end

  describe 'index' do
    context 'when the name is not a fork' do
      it 'has no index line' do
        expect(sut.call.grep(/index/)).to be_empty
      end
    end

    context 'when the name is a fork' do
      let(:name) { 'rec.benito ⑂ fandango' }
      let(:parent) { '/fixture/benito' }
      let(:parent_local) { '/fixture/benito/CLAUDE.local.md' }
      let(:index) { { name => 'CLAUDE.local.fandango.md' } }
      let(:text) { "# Locals\n\n- #{name}: CLAUDE.local.fandango.md\n" }

      before { stub(File).exist?(parent_local) { true } }

      it 'shows the line of the fork row in the parent local' do
        expect(sut.call.last).to eq("ok index: #{parent_local}:3")
      end

      context 'when the parent local has no row for the fork' do
        let(:index) { {} }

        it 'is bad' do
          expect(sut.call.last).to eq("bad index: no row in #{parent_local}")
        end
      end

      context 'when the fork has no parent' do
        let(:parent) { nil }

        it 'is bad with no parent local' do
          expect(sut.call.last).to eq('bad index: no row in none')
        end
      end

      context 'when the index holds only the bare fork row' do
        let(:index) { { 'fandango' => 'CLAUDE.local.fandango.md' } }
        let(:text) { "# Locals\n\n- fandango: CLAUDE.local.fandango.md\n" }

        it 'shows the line of the bare row' do
          expect(sut.call.last).to eq("ok index: #{parent_local}:3")
        end
      end

      context 'when a row with the same key is above the Locals heading' do
        let(:index) { { 'fandango' => 'CLAUDE.local.fandango.md' } }
        let(:text) do
          "- fandango: wrong\n# Locals\n\n" \
            "- fandango: CLAUDE.local.fandango.md\n"
        end

        it 'shows the line inside the Locals section' do
          expect(sut.call.last).to eq("ok index: #{parent_local}:4")
        end
      end
    end
  end

  describe '#ok?' do
    it 'is true when every check is ok' do
      expect(sut.ok?).to be true
    end

    context 'when the session is missing' do
      let(:rows) { [] }

      it 'is false' do
        expect(sut.ok?).to be false
      end
    end

    context 'when the session is at home' do
      let(:path) { "#{Dir.home}/CLAUDE.local.md" }

      it 'is true' do
        expect(sut.ok?).to be true
      end
    end

    context 'when the local is missing' do
      let(:exists) { false }

      it 'is false' do
        expect(sut.ok?).to be false
      end
    end
  end
end
