require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/resolver'

module Dude
  module Local
    describe Resolver do
      let(:sut) { described_class.new(input, claude) }
      let(:path) { sut.path }
      let(:input) { { 'session_id' => 'sid', 'cwd' => home } }
      let(:claude) { '/fixture/.claude' }
      let(:home) { '/fixture/silo' }
      let(:root) { "#{home}/CLAUDE.local.md" }
      let(:root_text) { nil }
      let(:don_text) { nil }
      let(:name) { 'silo' }
      let(:session) { Object.new }
      let(:idol_file) { "#{home}/.claude/silos/silo/CLAUDE.local.md" }
      let(:idol_local) { false }
      let(:full_dir) { "#{home}/.claude/silos/plum.kano" }
      let(:plum_dir) { false }
      let(:kent_text) { nil }
      let(:kent_root) { "#{home}/.claude/silos/kent/CLAUDE.local.md" }
      let(:kent_dir) { "#{home}/.claude/silos/kent" }
      let(:kent_on) { true }
      let(:registry) { Object.new }
      let(:rows) { Object.new }
      let(:restore) { Object.new }
      let(:roster) { {} }
      let(:doms) { {} }
      let(:want) { nil }

      before do
        stub(Dudes::Roster::Reader).new { registry }
        stub(registry).load
        stub(registry).roster { roster }
        stub(registry).doms { doms }
        stub(registry).all_doms { doms }
        stub(Claude::Session).new('sid', claude) { session }
        stub(session).name { name }
        stub(Files).exist?(anything) do |file|
          file.include?('/.claude/silos/') && !file.end_with?('.md')
        end
        stub(Files).directory?(anything) { false }
        stub(Files).directory?(kent_dir) { kent_on }
        stub(Files).directory?(full_dir) { plum_dir }
        stub(Files).realpath(anything) { |file| file }
        stub(Files).exist?(root) { !root_text.nil? }
        stub(Files).exist?(idol_file) { idol_local }
        stub(Files).exist?(kent_root) { !kent_text.nil? || idol_local }
        stub(Text).read(root) { root_text }
        stub(Text).read(kent_root) { kent_text }
        stub(Dudes::Moves::Trash::Rows).new { rows }
        stub(rows).row(anything) { nil }
        stub(Dudes::Moves::Trash::Fork::Restore).new { restore }
        stub(restore).call
        stub(Files).exist?("#{home}/CLAUDE.md") { !don_text.nil? }
        stub(Files).text("#{home}/CLAUDE.md") { don_text }
      end

      describe '#name' do
        let(:name) { 'session' }

        context 'when the input has a name' do
          let(:input) { { 'name' => 'silo', 'cwd' => home } }

          it('takes the input name') { expect(sut.name).to eq('silo') }
        end

        context 'when the input has only a session id' do
          it('takes the session name') { expect(sut.name).to eq('session') }
        end
      end

      describe '#candidates' do
        it('takes no nil fork') { expect(sut.candidates).to eq(['silo']) }
      end

      describe '.path_of' do
        let(:claude_path) { '/user/.claude' }
        let(:found) { described_class.path_of(nil) }

        before do
          stub(Env).home { '/user' }
          mock(Claude::Session).new(nil, claude_path) { session }.at_least(1)
        end

        it('reads the session at the claude path') do
          expect(found).to be_a(String)
        end
      end

      describe '.parent_path' do
        let(:path) { described_class.parent_path('wren') }
        let(:rows) do
          { 'wren' => { 'type' => 'core', 'home' => '/fixture/wren' } }
        end
        let(:want) { '/fixture/wren/CLAUDE.local.md' }

        before { stub(registry).known_rows { rows } }

        it('takes the known path') { expect(path).to eq(want) }
      end

      describe '#parent' do
        context 'when the name has no fork' do
          it('is nil') { expect(sut.parent).to be_nil }
        end

        context 'when the row has no cwd' do
          let(:input) { { 'session_id' => 'sid', 'cwd' => nil } }
          let(:name) { 'silo ⑂ zim' }

          before { stub(Files).realpath('') { raise Files::Gone } }

          it('is nil') { expect(sut.parent).to be_nil }
        end

        context 'when the fork is plain' do
          let(:name) { 'silo ⑂ zim' }

          it('is the owner') { expect(sut.parent).to eq(home) }
        end
      end

      describe 'a fork of a dude in the roster with no folder' do
        let(:name) { 'wren ⑂ moss' }
        let(:roster) do
          {
            'wren' => { 'type' => 'core' },
            'wren ⑂ moss' => { 'parent' => 'wren', 'fork' => 'moss' }
          }
        end
        let(:sibling_file) { '/fixture/wren/CLAUDE.local.md' }

        before do
          stub(Files).exist?(sibling_file) { true }
          stub(Text).read(sibling_file) do
            "# Locals\n\n- wren ⑂ moss: x.md\n"
          end
        end

        it('has no parent') { expect(sut.parent).to be_nil }
      end

      describe '#path of a session in the roster' do
        let(:cwd) { "#{home}/.claude/skills/silo" }
        let(:input) { { 'session_id' => 'sid', 'cwd' => cwd } }

        context 'when the session is a solo with a row home' do
          let(:name) { 'moss' }
          let(:roster) do
            { 'moss' => { 'type' => 'solo', 'home' => '/fixture/moss' } }
          end
          let(:want) { '/fixture/moss/CLAUDE.local.md' }

          it('takes the row home local') { expect(path).to eq(want) }
        end

        context 'when the fork has a row with its parent' do
          let(:name) { 'wren ⑂ moss' }
          let(:roster) do
            {
              'wren' => { 'type' => 'core', 'home' => '/fixture/wren/home' },
              'wren ⑂ moss' => { 'parent' => 'wren', 'fork' => 'moss' }
            }
          end
          let(:want) { '/fixture/wren/home/CLAUDE.local.moss.md' }

          it('takes the fork local in the parent home') do
            expect(path).to eq(want)
          end
        end

        context 'when the folder of the session holds its index' do
          let(:name) { 'moss' }
          let(:roster) do
            { 'moss' => { 'type' => 'solo', 'home' => '/fixture/moss' } }
          end
          let(:want) { '/fixture/moss/notes/CLAUDE.local.md' }

          before do
            stub(Files).exist?('/fixture/moss/CLAUDE.local.md') { true }
            stub(Text).read('/fixture/moss/CLAUDE.local.md') do
              "# Locals\n\n- moss: notes/CLAUDE.local.md\n"
            end
          end

          it('takes the indexed file') { expect(path).to eq(want) }
        end
      end

      describe 'a dude in the roster with no folder' do
        let(:name) { 'alpha' }
        let(:roster) { { 'alpha' => { 'type' => 'solo', 'dom' => 'bay' } } }
        let(:doms) { { 'bay' => {} } }
        let(:cwd_file) { "#{home}/.claude/silos/alpha/CLAUDE.local.md" }
        let(:user_file) { '/user/.claude/silos/alpha/CLAUDE.local.md' }

        before do
          stub(Env).home { '/user' }
          stub(Files).exist?(cwd_file) { true }
          stub(Files).exist?(user_file) { true }
        end

        it('takes no path') { expect(path).to be_nil }
        it('takes no dude dir') { expect(sut.dude_dir).to be_nil }
      end

      describe 'the default files' do
        let(:bare) { described_class.new({ 'cwd' => home }, claude) }

        before { mock(Files).realpath(home) { home } }

        it('reads the cwd with File') { expect(bare.home).to eq(home) }
      end

      describe '#path' do
        context 'when the root local indexes another idol fork' do
          let(:name) { 'zoo.kent ⑂ agg' }
          let(:root_text) do
            "# Locals\n\n- zoo.kent ⑂ agg: agg/CLAUDE.local.md\n"
          end
          let(:want) { "#{home}/agg/CLAUDE.local.md" }

          it('takes the indexed local') { expect(path).to eq(want) }
        end

        context 'when the root and the dude home both index a fork' do
          let(:name) { 'zoo.kent ⑂ agg' }
          let(:root_text) do
            "# Locals\n\n- zoo.kent ⑂ agg: CLAUDE.local.agg.md\n"
          end
          let(:kent_text) { "# Locals\n\n- agg: agg/CLAUDE.local.md\n" }
          let(:want) { "#{home}/.claude/silos/kent/agg/CLAUDE.local.md" }

          it('takes the dude home local') { expect(path).to eq(want) }
        end

        it('takes the root local of the home') { expect(path).to eq(root) }

        context 'when the session has no name' do
          let(:name) { nil }

          it('takes the root local of the home') { expect(path).to eq(root) }
        end

        context 'when the root local indexes the session name' do
          let(:name) { 'quail' }
          let(:root_text) do
            "# Locals\n\n- quail: /fixture/quail/CLAUDE.local.md\n"
          end
          let(:want) { '/fixture/quail/CLAUDE.local.md' }

          it('takes the indexed local') { expect(path).to eq(want) }
        end

        context 'when the root local is not there' do
          before { dont_allow(Text).read(root) }

          it('does not read a missing index') { expect(path).to eq(root) }
        end

        describe '#indexed' do
          context 'with no home' do
            before { stub(Files).realpath(home) { raise Files::Gone } }

            it('gives no entry') { expect(sut.indexed(['silo'])).to be_nil }
          end
        end

        context 'when the cwd is missing' do
          before { stub(Files).realpath(home) { raise Files::Gone } }

          it('takes no path') { expect(path).to be_nil }
        end

        context 'when the session is the don of its dom home with a dude dir' do
          let(:home) { '/fixture/ghost' }
          let(:name) { 'el' }
          let(:don_text) { "| @el | don |\n" }
          let(:want) { "#{home}/CLAUDE.local.md" }

          before do
            stub(Files).directory?("#{home}/.claude/silos/el") { true }
          end

          it('takes the root local of the dom home') do
            expect(path).to eq(want)
          end
        end

        context 'when a listed dude is the don and its folder is elsewhere' do
          let(:home) { '/fixture/bay' }
          let(:name) { 'bay' }
          let(:elsewhere) { '/fixture/elsewhere' }
          let(:don_text) { "| @bay | don |\n" }
          let(:roster) do
            {
              'bay' => {
                'type' => 'core', 'dom' => 'bay', 'home' => elsewhere
              }
            }
          end
          let(:doms) { { 'bay' => { 'path' => '/fixture/dom/bay' } } }
          let(:want) { '/fixture/elsewhere/CLAUDE.local.md' }

          it('takes the local of its folder') { expect(path).to eq(want) }
        end

        context 'when the name is an idol with a local' do
          let(:name) { 'dude.kent' }
          let(:idol_file) { "#{home}/.claude/silos/kent/CLAUDE.local.md" }
          let(:idol_local) { true }

          it('takes the idol local') { expect(path).to eq(idol_file) }
        end

        context 'when a dotted fork has a dude dir of its base and no parent' do
          let(:name) { 'plum.kano ⑂ zim' }
          let(:plum_dir) { true }

          it('takes no path') { expect(path).to be_nil }
        end

        context 'when the index row has a trailing space' do
          let(:name) { 'pro' }
          let(:root_text) { "# Locals\n\n- pro: pro/CLAUDE.local.md  \n" }
          let(:want) { "#{home}/pro/CLAUDE.local.md" }

          it('takes the local without the space') { expect(path).to eq(want) }
        end

        context 'when the indexed local is a link' do
          let(:name) { 'pro' }
          let(:root_text) { "# Locals\n\n- pro: pro/CLAUDE.local.md\n" }
          let(:want) { '/fixture/real/CLAUDE.local.md' }

          before do
            stub(Files).exist?("#{home}/pro/CLAUDE.local.md") { true }
            stub(Files).realpath("#{home}/pro/CLAUDE.local.md") { want }
          end

          it('takes the real path') { expect(path).to eq(want) }
        end

        context 'when a fork of an idol has an index row in the idol local' do
          let(:name) { 'rec.kent ⑂ fandango' }
          let(:kent_text) { "# Locals\n\n- fandango: x.md\n" }
          let(:want) { "#{home}/.claude/silos/kent/x.md" }

          it('takes the indexed idol local') { expect(path).to eq(want) }
        end

        context 'when a dotted fork has the name of a plain fork of the home' do
          let(:home) { '/fixture/rec' }
          let(:name) { 'rec.benito ⑂ fandango' }
          let(:root_text) do
            "# Locals\n\n- fandango: fandango/CLAUDE.local.md\n"
          end
          let(:want) { "#{home}/.claude/silos/benito/CLAUDE.local.fandango.md" }

          before do
            stub(Files).directory?("#{home}/.claude/silos/benito") { true }
          end

          it('takes the fork local of the parent') { expect(path).to eq(want) }
        end

        context 'when a dotted fork has a plain row in the parent local' do
          let(:name) { 'rec.kent ⑂ fandango' }
          let(:kent_text) do
            "# Locals\n\n- rec ⑂ fandango: wrong/CLAUDE.local.md\n"
          end
          let(:want) { "#{home}/.claude/silos/kent/CLAUDE.local.fandango.md" }

          it('takes the fork local of the idol') { expect(path).to eq(want) }
        end

        context 'when the owner local has the full name row and the bare row' do
          let(:home) { '/fixture/rec' }
          let(:name) { 'pdd ⑂ fandango' }
          let(:pdd_root) { '/fixture/pdd/CLAUDE.local.md' }
          let(:pdd_text) do
            "# Locals\n\n- pdd ⑂ fandango: a/CLAUDE.local.md\n" \
          "- fandango: b/CLAUDE.local.md\n"
          end
          let(:want) { '/fixture/pdd/a/CLAUDE.local.md' }

          before do
            stub(Files).exist?(pdd_root) { true }
            stub(Text).read(pdd_root) { pdd_text }
          end

          it('takes the full name row first') { expect(path).to eq(want) }
        end

        context 'when the plain fork parent keeps its local in the home' do
          let(:name) { 'pf ⑂ fandango' }
          let(:root_text) do
            "# pf local\n\n## Rulings\n\n# Locals\n\n" \
          "- pf ⑂ fandango: CLAUDE.local.fandango.md\n"
          end
          let(:want) { "#{home}/CLAUDE.local.fandango.md" }

          it('is the home') { expect(sut.parent).to eq(home) }
        end

        context 'when the fork parent has no local and is not the home' do
          let(:name) { 'elle ⑂ local' }

          it('takes no path') { expect(path).to be_nil }
        end

        context 'when the name has a fork' do
          let(:name) { 'silo ⑂ zim' }
          let(:want) { "#{home}/CLAUDE.local.zim.md" }

          it('takes the fork local in the home') { expect(path).to eq(want) }

          context 'when the root local indexes the fork' do
            let(:root_text) { "# Locals\n\n- zim: zim/CLAUDE.local.md\n" }
            let(:want) { "#{home}/zim/CLAUDE.local.md" }

            it('takes the indexed local') { expect(path).to eq(want) }
          end

          context 'when the index lists another fork' do
            let(:root_text) { "# Locals\n\n- ash: ash/CLAUDE.local.md\n" }

            it('takes the fork local in the home') { expect(path).to eq(want) }
          end
        end
      end

      describe 'a plain fork' do
        let(:name) { 'silo ⑂ zim' }
        let(:local_file) { "#{home}/CLAUDE.local.zim.md" }
        let(:restorer) { Dudes::Moves::Trash::Fork::Restore }

        before do
          mock(restorer).new('silo', home, local_file) { restore }
          mock(restore).call
        end

        it('asks the restore') { expect(path).to eq(local_file) }
      end
    end
  end
end
