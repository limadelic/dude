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
      let(:full_file) { "#{home}/.claude/silos/plum.kano/CLAUDE.local.md" }
      let(:plum_local) { false }
      let(:full_dir) { "#{home}/.claude/silos/plum.kano" }
      let(:plum_dir) { false }
      let(:kent_text) { nil }
      let(:kent_root) { "#{home}/.claude/silos/kent/CLAUDE.local.md" }
      let(:kent_dir) { "#{home}/.claude/silos/kent" }
      let(:kent_on) { true }
      let(:registry) { Object.new }
      let(:rows) { Object.new }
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
        stub(Files).exist?(full_file) { plum_local }
        stub(Files).exist?(kent_root) { !kent_text.nil? || idol_local }
        stub(Text).read(root) { root_text }
        stub(Text).read(kent_root) { kent_text }
        stub(Dudes::Moves::Trash::Rows).new { rows }
        stub(rows).newest(anything) { nil }
        stub(rows).row(anything) { nil }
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
          it('takes no path') { expect(path).to be_nil }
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

        context(
          'when the local is in a dom dude dir and the cwd is a subfolder'
        ) do
          let(:name) { 'moss' }
          let(:roster) do
            {
              'moss' => {
                'type' => 'solo', 'dom' => 'bay', 'home' => '/fixture/moss'
              }
            }
          end
          let(:doms) { { 'bay' => { 'path' => '/fixture/dom/bay' } } }
          let(:want) { '/fixture/dom/bay/.claude/silos/moss/CLAUDE.local.md' }

          before do
            stub(Files).exist?(want) { true }
            stub(Text).read(want) { '' }
          end

          it('takes the dom dude dir local') { expect(path).to eq(want) }
        end

        context(
          'when the local is in a dom dudes dir and the cwd is a subfolder'
        ) do
          let(:name) { 'moss' }
          let(:roster) do
            {
              'moss' => {
                'type' => 'solo', 'dom' => 'bay', 'home' => '/fixture/moss'
              }
            }
          end
          let(:doms) { { 'bay' => { 'path' => '/fixture/dom/bay' } } }
          let(:want) { '/fixture/dom/bay/.claude/dudes/moss/CLAUDE.local.md' }

          before do
            stub(Files).exist?(want) { true }
            stub(Text).read(want) { '' }
          end

          it('takes the dom dudes dir local') { expect(path).to eq(want) }
        end

        context 'when the session is an idol of a dom' do
          let(:name) { 'bay.oak' }
          let(:roster) do
            {
              'bay.oak' => {
                'type' => 'idol', 'dom' => 'bay', 'home' => '/bob'
              }
            }
          end
          let(:doms) { { 'bay' => { 'path' => '/fixture/dom/bay' } } }
          let(:want) { '/fixture/dom/bay/.claude/silos/oak/CLAUDE.local.md' }

          it('takes the dom dude dir local') { expect(path).to eq(want) }
        end

        context 'when two idols of the same role are in two doms' do
          let(:roster) do
            {
              'bay.oak' => { 'type' => 'idol', 'dom' => 'bay' },
              'reed.oak' => { 'type' => 'idol', 'dom' => 'reed' }
            }
          end
          let(:doms) do
            {
              'bay' => { 'path' => '/fixture/dom/bay' },
              'reed' => { 'path' => '/fixture/dom/reed' }
            }
          end

          context 'when the session is in the first dom' do
            let(:name) { 'bay.oak' }
            let(:want) { '/fixture/dom/bay/.claude/silos/oak/CLAUDE.local.md' }

            it('takes the first dom local') { expect(path).to eq(want) }
          end

          context 'when the session is in the second dom' do
            let(:name) { 'reed.oak' }
            let(:want) { '/fixture/dom/reed/.claude/silos/oak/CLAUDE.local.md' }

            it('takes the second dom local') { expect(path).to eq(want) }
          end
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

        context 'when the fork has no row and its parent is in the roster' do
          let(:name) { 'wren ⑂ moss' }
          let(:roster) do
            { 'wren' => { 'type' => 'core', 'home' => '/fixture/wren/home' } }
          end

          it('takes no path') { expect(path).to be_nil }
        end

        context 'when the fork is of an idol in a dom' do
          let(:name) { 'bay.oak ⑂ fern' }
          let(:roster) do
            {
              'bay.oak' => { 'type' => 'idol', 'dom' => 'bay' },
              'bay.oak ⑂ fern' => { 'parent' => 'bay.oak', 'fork' => 'fern' }
            }
          end
          let(:doms) { { 'bay' => { 'path' => '/fixture/dom/bay' } } }
          let(:want) do
            '/fixture/dom/bay/.claude/silos/oak/CLAUDE.local.fern.md'
          end

          it('takes the fork local of the dom') { expect(path).to eq(want) }
        end

        context 'when the session is a solo with no folder' do
          let(:name) { 'moss' }
          let(:roster) { { 'moss' => { 'type' => 'solo' } } }

          it('takes no path') { expect(path).to be_nil }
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

        context 'when the session is not in the roster' do
          let(:name) { 'nobody' }
          let(:want) { "#{home}/.claude/skills/silo/CLAUDE.local.md" }

          it('takes the root local of the cwd') { expect(path).to eq(want) }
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

        context 'when the root local indexes a name without a fork' do
          let(:name) { 'pro' }
          let(:root_text) { "# Locals\n\n- pro: pro/CLAUDE.local.md\n" }
          let(:want) { "#{home}/pro/CLAUDE.local.md" }

          it('takes the indexed local') { expect(path).to eq(want) }
        end

        context 'when the index row has a note after its name' do
          let(:name) { 'zoo.bob ⑂ pr' }
          let(:root_text) do
            "# Locals\n\n- zoo.bob ⑂ pr (every zoo.bob fork): " \
          "pr/CLAUDE.local.md\n"
          end
          let(:want) { "#{home}/pr/CLAUDE.local.md" }

          it('takes the indexed local') { expect(path).to eq(want) }
        end

        context 'when the index row has a placeholder in its name' do
          let(:name) { 'zoo.bob ⑂ 123' }
          let(:root_text) do
            "# Locals\n\n- zoo.bob ⑂ <pr>: pr/CLAUDE.local.md\n"
          end
          let(:want) { "#{home}/pr/CLAUDE.local.md" }

          it('takes the placeholder row') { expect(path).to eq(want) }
        end

        context 'when an exact row and a placeholder row both match' do
          let(:name) { 'zoo.bob ⑂ 123' }
          let(:root_text) do
            "# Locals\n\n- zoo.bob ⑂ <pr>: any/CLAUDE.local.md\n" \
          "- zoo.bob ⑂ 123: exact/CLAUDE.local.md\n"
          end
          let(:want) { "#{home}/exact/CLAUDE.local.md" }

          it('takes the exact row') { expect(path).to eq(want) }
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
          it('gives no entry') { expect(sut.indexed(['silo'])).to be_nil }

          context 'with no home' do
            before { stub(Files).realpath(home) { raise Files::Gone } }

            it('gives no entry') { expect(sut.indexed(['silo'])).to be_nil }
          end
        end

        context 'when the cwd is missing' do
          before { stub(Files).realpath(home) { raise Files::Gone } }

          it('takes no path') { expect(path).to be_nil }
        end

        context 'when the root local cannot be read' do
          let(:root_text) { 'x' }

          before { stub(Text).read(root) { '' } }

          it('takes the root local of the home') { expect(path).to eq(root) }
        end

        context 'when the session is rec in its rec home' do
          let(:home) { '/fixture/rec' }
          let(:name) { 'rec' }
          let(:idol_file) { "#{home}/.claude/silos/rec/CLAUDE.local.md" }
          let(:want) { '/fixture/rec/CLAUDE.local.md' }

          it('takes the root local of the home') { expect(path).to eq(want) }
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

        context(
          'when the session is the don named in the header of its dom home'
        ) do
          let(:home) { '/fixture/elita' }
          let(:name) { 'elita' }
          let(:don_text) { "Dom:\n\nName: elita\nDesc: x\nDon: @elita\n" }
          let(:want) { "#{home}/CLAUDE.local.md" }

          before do
            stub(Files).directory?("#{home}/.claude/silos/elita") { true }
          end

          it('takes the root local of the dom home') do
            expect(path).to eq(want)
          end
        end

        context 'when the don has a dotted sibling dude dir' do
          let(:home) { '/fixture/plum' }
          let(:name) { 'plum' }
          let(:don_text) { "| @plum | don |\n" }
          let(:want) { "#{home}/CLAUDE.local.md" }

          before do
            stub(Files).directory?("#{home}/.claude/silos/plum") { true }
            stub(Files).directory?("#{home}/.claude/silos/plum.kano") { true }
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

        context 'when the name is an idol without a local' do
          let(:name) { 'dude.kent' }
          let(:kent_on) { false }

          it('takes the root local of the home') { expect(path).to eq(root) }
        end

        context 'when the plain name has a local under its dude' do
          let(:name) { 'sonos' }
          let(:idol_file) { "#{home}/.claude/silos/sonos/CLAUDE.local.md" }
          let(:idol_local) { true }

          it('takes the dude local') { expect(path).to eq(idol_file) }
        end

        context 'when a fork of an idol has an index row in the idol local' do
          let(:name) { 'rec.kent ⑂ fandango' }
          let(:kent_text) { "# Locals\n\n- fandango: x.md\n" }
          let(:want) { "#{home}/.claude/silos/kent/x.md" }

          it('takes the indexed idol local') { expect(path).to eq(want) }
        end

        context 'when the dom root indexes the bare fork of an idol fork' do
          let(:name) { 'rec.kent ⑂ fandango' }
          let(:root_text) { "# Locals\n\n- fandango: x\n" }
          let(:want) { "#{home}/.claude/silos/kent/CLAUDE.local.fandango.md" }

          it('takes the fork local of the idol') { expect(path).to eq(want) }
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

        context 'when a plain fork of the home has the same index row' do
          let(:home) { '/fixture/rec' }
          let(:name) { 'rec ⑂ fandango' }
          let(:root_text) do
            "# Locals\n\n- fandango: fandango/CLAUDE.local.md\n"
          end
          let(:want) { '/fixture/rec/fandango/CLAUDE.local.md' }

          it('takes the indexed home local') { expect(path).to eq(want) }
        end

        context 'when the name is a fork of an idol without an index row' do
          let(:name) { 'rec.kent ⑂ fandango' }
          let(:want) { "#{home}/.claude/silos/kent/CLAUDE.local.fandango.md" }

          it('takes the fork local of the idol') { expect(path).to eq(want) }
        end

        context 'when a dotted fork has no dude dir of its parent' do
          let(:name) { 'silo.kent ⑂ zim' }
          let(:kent_on) { false }

          it('takes no path') { expect(path).to be_nil }
        end

        context(
          'when a dotted fork has the full name row in the parent local'
        ) do
          let(:name) { 'silo.kent ⑂ zim' }
          let(:kent_text) do
            "# Locals\n\n- silo.kent ⑂ zim: zim/CLAUDE.local.md\n"
          end
          let(:want) { "#{home}/.claude/silos/kent/zim/CLAUDE.local.md" }

          it('takes the full name row') { expect(path).to eq(want) }
        end

        context 'when a dotted fork has a plain row in the parent local' do
          let(:name) { 'rec.kent ⑂ fandango' }
          let(:kent_text) do
            "# Locals\n\n- rec ⑂ fandango: wrong/CLAUDE.local.md\n"
          end
          let(:want) { "#{home}/.claude/silos/kent/CLAUDE.local.fandango.md" }

          it('takes the fork local of the idol') { expect(path).to eq(want) }
        end

        context 'when a dotted fork has an index row of plain words' do
          let(:name) { 'rec.kent ⑂ pro' }
          let(:kent_text) do
            "# Locals\n\n- pro: Pro work goes to the rec.kent ⑂ pro fork.\n"
          end
          let(:want) { "#{home}/.claude/silos/kent/CLAUDE.local.pro.md" }

          it('takes the fork local of the idol') { expect(path).to eq(want) }
        end

        context 'when a dotted fork has an index row of a path ending in md' do
          let(:name) { 'rec.kent ⑂ pro' }
          let(:kent_text) { "# Locals\n\n- pro: pro/CLAUDE.local.md\n" }
          let(:want) { "#{home}/.claude/silos/kent/pro/CLAUDE.local.md" }

          it('takes the indexed local') { expect(path).to eq(want) }
        end

        context(
          'when a dotted fork has an index row of a path not ending in md'
        ) do
          let(:name) { 'rec.kent ⑂ pro' }
          let(:kent_text) { "# Locals\n\n- pro: pro/notes.txt\n" }
          let(:want) { "#{home}/.claude/silos/kent/CLAUDE.local.pro.md" }

          it('takes the fork local of the idol') { expect(path).to eq(want) }
        end

        context 'when a plain fork has the full name row in the owner local' do
          let(:home) { '/fixture/rec' }
          let(:name) { 'pdd ⑂ fandango' }
          let(:pdd_root) { '/fixture/pdd/CLAUDE.local.md' }
          let(:pdd_text) do
            "# Locals\n\n- pdd ⑂ fandango: fandango/CLAUDE.local.md\n"
          end
          let(:want) { '/fixture/pdd/fandango/CLAUDE.local.md' }

          before do
            stub(Files).exist?(pdd_root) { true }
            stub(Text).read(pdd_root) { pdd_text }
          end

          it('takes the full name row of the owner') do
            expect(path).to eq(want)
          end
        end

        context 'when a plain fork has the bare row in the owner local' do
          let(:home) { '/fixture/rec' }
          let(:name) { 'pdd ⑂ fandango' }
          let(:pdd_root) { '/fixture/pdd/CLAUDE.local.md' }
          let(:want) { '/fixture/pdd/x.md' }

          before do
            stub(Files).exist?(pdd_root) { true }
            stub(Text).read(pdd_root) do
              "# Locals\n\n- fandango: x.md\n"
            end
          end

          it('takes the bare row of the owner') { expect(path).to eq(want) }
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
          it('takes the full name row of the home') { expect(path).to eq(want) }
        end

        context 'when the fork parent has no local and is not the home' do
          let(:name) { 'elle ⑂ local' }

          it('takes no path') { expect(path).to be_nil }
        end

        context 'when a plain fork is indexed' do
          let(:name) { 'silo ⑂ fandango' }
          let(:root_text) do
            "# Locals\n\n- fandango: fandango/CLAUDE.local.md\n"
          end
          let(:want) { "#{home}/fandango/CLAUDE.local.md" }

          it('takes the indexed local') { expect(path).to eq(want) }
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

          context 'when the fork is listed outside the Locals heading' do
            let(:root_text) { "# Other\n\n- zim: zim/CLAUDE.local.md\n" }

            it('takes the fork local in the home') { expect(path).to eq(want) }
          end

          context 'when the index is cut by a second level heading' do
            let(:root_text) do
              "# Locals\n\n- ash: ash/CLAUDE.local.md\n\n" \
            "## Notes\n\n- zim: zim/CLAUDE.local.md\n"
            end

            it('takes the fork local in the home') { expect(path).to eq(want) }
          end

          context 'when the index is cut by a bare hash line' do
            let(:root_text) do
              "# Locals\n\n- ash: ash/CLAUDE.local.md\n#\n" \
            "- zim: zim/CLAUDE.local.md\n"
            end

            it('takes the fork local in the home') { expect(path).to eq(want) }
          end

          context 'when the index key has a regex character' do
            let(:name) { 'silo ⑂ a.b' }
            let(:root_text) do
              "# Locals\n\n- aXb: wrong/CLAUDE.local.md\n" \
            "- a.b: right/CLAUDE.local.md\n"
            end
            let(:want) { "#{home}/right/CLAUDE.local.md" }

            it('takes the row with the same key') { expect(path).to eq(want) }
          end

          context 'when the index has the full fork name' do
            let(:root_text) do
              "# Locals\n\n- silo ⑂ zim: full/CLAUDE.local.md\n"
            end
            let(:want) { "#{home}/full/CLAUDE.local.md" }

            it('takes the full name row') { expect(path).to eq(want) }
          end

          context 'when the fork is listed under a heading after Locals' do
            let(:root_text) do
              "# Locals\n\n- ash: ash/CLAUDE.local.md\n\n" \
            "# Other\n\n- zim: zim/CLAUDE.local.md\n"
            end

            it('takes the fork local in the home') { expect(path).to eq(want) }
          end
        end
      end

      describe 'a fork whose parent home is gone and is in the trash' do
        let(:name) { 'silo ⑂ zim' }
        let(:stay) { Object.new }
        let(:trashed) { '/trash/silo' }
        let(:local_file) { "#{home}/CLAUDE.local.zim.md" }

        before do
          stub(Files).exist?(home) { false }
          stub(rows).newest('silo') { trashed }
        end

        context 'when the path has no file' do
          before do
            stub(Files).exist?(local_file) { false }
            mock(Dudes::Moves::Trash::Stay).new('silo', home, trashed) { stay }
            mock(stay).call
          end

          it('calls stay') { expect(path).to eq(local_file) }
        end

        context 'when the path has a file' do
          before do
            stub(Files).exist?(local_file) { true }
            dont_allow(Dudes::Moves::Trash::Stay).new
          end

          it('keeps the file') { expect(path).to eq(local_file) }
        end

        context 'when the parent home is there' do
          before do
            stub(Files).exist?(home) { true }
            stub(Files).entries(home) { ['CLAUDE.md'] }
            dont_allow(Dudes::Moves::Trash::Stay).new
          end

          it('asks nothing of the trash') { expect(path).to eq(local_file) }
        end
      end
    end
  end
end
