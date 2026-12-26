require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/resolver'

describe Dude::Local::Resolver do
  include RR::DSL

  let(:sut) { described_class.new(input, claude) }
  let(:input) { { 'session_id' => 'sid', 'cwd' => home } }
  let(:claude) { '/fixture/.claude' }
  let(:home) { '/fixture/silo' }
  let(:root) { "#{home}/CLAUDE.local.md" }
  let(:root_text) { nil }
  let(:don_text) { nil }
  let(:name) { 'silo' }
  let(:session) { Object.new }
  let(:idol_file) { "#{home}/.claude/silos/silo/CLAUDE.local.md" }
  let(:idol_exists) { false }
  let(:full_file) { "#{home}/.claude/silos/plum.kano/CLAUDE.local.md" }
  let(:full_exists) { false }
  let(:full_dir) { "#{home}/.claude/silos/plum.kano" }
  let(:full_dir_exists) { false }
  let(:kent_text) { nil }
  let(:kent_root) { "#{home}/.claude/silos/kent/CLAUDE.local.md" }
  let(:kent_dir) { "#{home}/.claude/silos/kent" }
  let(:kent_dir_exists) { true }
  let(:registry) { Object.new }
  let(:roster) { {} }
  let(:doms) { {} }

  before do
    stub(Dude::Transcript::DudeRegistry).new { registry }
    stub(registry).load
    stub(registry).roster { roster }
    stub(registry).doms { doms }
    stub(registry).all_doms { doms }
    stub(File).exist?(anything) do |path|
      path.include?('/.claude/silos/') && !path.end_with?('.md')
    end
    stub(File).directory?(anything) { false }
    stub(File).directory?(kent_dir) { kent_dir_exists }
    stub(File).realpath(anything) { |path| path }
    stub(Dude::Local::Session).new('sid', claude) { session }
    stub(session).name { name }
    stub(File).realpath(home) { home }
    stub(File).exist?(root) { !root_text.nil? }
    stub(File).exist?(idol_file) { idol_exists }
    stub(File).exist?(full_file) { full_exists }
    stub(File).directory?(full_dir) { full_dir_exists }
    stub(File).read(root) { root_text }
    stub(File).exist?(kent_root) { !kent_text.nil? || idol_exists }
    stub(File).read(kent_root) { kent_text }
    stub(File).exist?("#{home}/CLAUDE.md") { !don_text.nil? }
    stub(File).read("#{home}/CLAUDE.md") { don_text }
  end

  describe '#name' do
    let(:name) { 'session' }

    context 'when the input has a name' do
      let(:input) { { 'name' => 'silo', 'cwd' => home } }

      it 'takes the name of the input' do
        expect(sut.name).to eq('silo')
      end
    end

    context 'when the input has only a session id' do
      it 'takes the name of the session' do
        expect(sut.name).to eq('session')
      end
    end
  end

  describe '.dude' do
    it 'is the dude base name of a dom name with a fork' do
      expect(described_class.dude('dude.kent ⑂ fandango')).to eq('kent')
    end

    it 'is the last part of a dotted name' do
      expect(described_class.dude('a.b.c')).to eq('c')
    end

    it 'is the name when there is no dom or fork' do
      expect(described_class.dude('kent')).to eq('kent')
    end
  end

  describe '.parent_path' do
    it 'resolves the path of a name with its known rows' do
      stub(described_class).new(
        { 'name' => 'wren', 'known' => true }, "#{Dir.home}/.claude"
      ) { Struct.new(:path).new('/fixture/wren/CLAUDE.local.md') }

      expect(described_class.parent_path('wren'))
        .to eq('/fixture/wren/CLAUDE.local.md')
    end
  end

  describe '#parent' do
    context 'when the name has no fork' do
      it 'is nil' do
        expect(sut.parent).to be_nil
      end
    end

    context 'when the fork is of a dotted name without a dude dir' do
      let(:name) { 'plum.kano ⑂ zim' }

      it 'is nil' do
        expect(sut.parent).to be_nil
      end
    end

    context 'when the row has no cwd' do
      let(:input) { { 'session_id' => 'sid', 'cwd' => nil } }
      let(:name) { 'silo ⑂ zim' }

      before { stub(File).realpath('') { raise Errno::ENOENT } }

      it 'is nil' do
        expect(sut.parent).to be_nil
      end

      it 'takes no path' do
        expect(sut.path).to be_nil
      end
    end

    context 'when the fork is of a dotted name with a dude dir' do
      let(:name) { 'plum.kano ⑂ zim' }

      before { stub(File).directory?("#{home}/.claude/silos/kano") { true } }

      it 'is the dude dir of the parent' do
        expect(sut.parent).to eq("#{home}/.claude/silos/kano")
      end
    end

    context 'when the fork is plain' do
      let(:name) { 'silo ⑂ zim' }

      it 'is the owner of the fork' do
        expect(sut.parent).to eq(home)
      end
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
      stub(File).exist?(sibling_file) { true }
      stub(File).read(sibling_file) { "# Locals\n\n- wren ⑂ moss: x.md\n" }
    end

    it 'has no parent, not the sibling folder of the parent' do
      expect(sut.parent).to be_nil
    end
  end

  describe '#path of a session in the roster' do
    let(:cwd) { "#{home}/.claude/skills/silo" }
    let(:input) { { 'session_id' => 'sid', 'cwd' => cwd } }

    context 'when the session is a solo with a row home' do
      let(:name) { 'moss' }
      let(:roster) do
        { 'moss' => { 'type' => 'solo', 'home' => '/fixture/moss' } }
      end

      it 'takes the local of the row home, not the cwd' do
        expect(sut.path).to eq('/fixture/moss/CLAUDE.local.md')
      end
    end

    context 'when the local is in a dom dude dir and the cwd is a subfolder' do
      let(:name) { 'moss' }
      let(:roster) do
        {
          'moss' => {
            'type' => 'solo', 'dom' => 'bay', 'home' => '/fixture/moss'
          }
        }
      end
      let(:doms) { { 'bay' => { 'path' => '/fixture/dom/bay' } } }

      let(:dude_file) { '/fixture/dom/bay/.claude/silos/moss/CLAUDE.local.md' }

      before do
        stub(File).exist?(dude_file) { true }
        stub(File).read(dude_file) { '' }
      end

      it 'takes the dom dude dir local, not the cwd' do
        expect(sut.path).to eq(
          '/fixture/dom/bay/.claude/silos/moss/CLAUDE.local.md'
        )
      end
    end

    context 'when the local is in a dom dudes dir and the cwd is a subfolder' do
      let(:name) { 'moss' }
      let(:roster) do
        {
          'moss' => {
            'type' => 'solo', 'dom' => 'bay', 'home' => '/fixture/moss'
          }
        }
      end
      let(:doms) { { 'bay' => { 'path' => '/fixture/dom/bay' } } }

      let(:dudes_file) { '/fixture/dom/bay/.claude/dudes/moss/CLAUDE.local.md' }

      before do
        stub(File).exist?(dudes_file) { true }
        stub(File).read(dudes_file) { '' }
      end

      it 'takes the dom dudes dir local, not the cwd' do
        expect(sut.path).to eq(
          '/fixture/dom/bay/.claude/dudes/moss/CLAUDE.local.md'
        )
      end
    end

    context 'when the session is an idol of a dom' do
      let(:name) { 'bay.oak' }
      let(:roster) do
        {
          'bay.oak' => { 'type' => 'idol', 'dom' => 'bay', 'home' => '/bob' }
        }
      end
      let(:doms) { { 'bay' => { 'path' => '/fixture/dom/bay' } } }

      it 'takes the local of the dude dir under the dom path, not the home' do
        expect(sut.path).to eq(
          '/fixture/dom/bay/.claude/silos/oak/CLAUDE.local.md'
        )
      end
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

        it 'takes the local under the first dom' do
          expect(sut.path).to eq(
            '/fixture/dom/bay/.claude/silos/oak/CLAUDE.local.md'
          )
        end
      end

      context 'when the session is in the second dom' do
        let(:name) { 'reed.oak' }

        it 'takes the local under the second dom' do
          expect(sut.path).to eq(
            '/fixture/dom/reed/.claude/silos/oak/CLAUDE.local.md'
          )
        end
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

      it 'takes the fork local in the parent home, not the cwd' do
        expect(sut.path).to eq('/fixture/wren/home/CLAUDE.local.moss.md')
      end
    end

    context 'when the fork has no row and its parent is in the roster' do
      let(:name) { 'wren ⑂ moss' }
      let(:roster) do
        { 'wren' => { 'type' => 'core', 'home' => '/fixture/wren/home' } }
      end

      it 'takes no fork local in the parent home, a name is not a fork' do
        expect(sut.path).to be_nil
      end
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

      it 'takes the fork local under the idol dude dir of the dom' do
        expect(sut.path).to eq(
          '/fixture/dom/bay/.claude/silos/oak/CLAUDE.local.fern.md'
        )
      end
    end

    context 'when the session is a solo with no folder' do
      let(:name) { 'moss' }
      let(:roster) { { 'moss' => { 'type' => 'solo' } } }

      it 'takes no path, not the cwd' do
        expect(sut.path).to be_nil
      end
    end

    context 'when the folder of the session holds its index' do
      let(:name) { 'moss' }
      let(:roster) do
        { 'moss' => { 'type' => 'solo', 'home' => '/fixture/moss' } }
      end
      let(:index) { "# Locals\n\n- moss: notes/CLAUDE.local.md\n" }

      before do
        stub(File).exist?('/fixture/moss/CLAUDE.local.md') { true }
        stub(File).read('/fixture/moss/CLAUDE.local.md') { index }
      end

      it 'takes the file that the folder index names, not the cwd' do
        expect(sut.path).to eq('/fixture/moss/notes/CLAUDE.local.md')
      end
    end

    context 'when the session is not in the roster' do
      let(:name) { 'nobody' }

      it 'takes the root local of the cwd' do
        expect(sut.path).to eq("#{home}/.claude/skills/silo/CLAUDE.local.md")
      end
    end
  end

  describe 'a dude in the roster with no folder' do
    let(:name) { 'alpha' }
    let(:roster) { { 'alpha' => { 'type' => 'solo', 'dom' => 'bay' } } }
    let(:doms) { { 'bay' => {} } }
    let(:cwd_file) { "#{home}/.claude/silos/alpha/CLAUDE.local.md" }
    let(:user_file) { '/user/.claude/silos/alpha/CLAUDE.local.md' }

    before do
      stub(Dir).home { '/user' }
      stub(File).exist?(cwd_file) { true }
      stub(File).exist?(user_file) { true }
    end

    it 'takes no path, not the cwd or the user home' do
      expect(sut.path).to be_nil
    end
  end

  describe '#path' do
    context 'when the root local indexes another idol fork' do
      let(:name) { 'zoo.kent ⑂ agg' }
      let(:root_text) do
        "# Locals\n\n- zoo.kent ⑂ agg: agg/CLAUDE.local.md\n"
      end

      it 'takes the indexed local' do
        expect(sut.path).to eq("#{home}/agg/CLAUDE.local.md")
      end
    end

    context 'when the root and the dude home both index a fork' do
      let(:name) { 'zoo.kent ⑂ agg' }
      let(:root_text) { "# Locals\n\n- zoo.kent ⑂ agg: CLAUDE.local.agg.md\n" }
      let(:kent_text) { "# Locals\n\n- agg: agg/CLAUDE.local.md\n" }

      it 'takes the dude home local' do
        expect(sut.path).to eq("#{home}/.claude/silos/kent/agg/CLAUDE.local.md")
      end
    end

    context 'when the root local indexes a name without a fork' do
      let(:name) { 'pro' }
      let(:root_text) { "# Locals\n\n- pro: pro/CLAUDE.local.md\n" }

      it 'takes the indexed local' do
        expect(sut.path).to eq("#{home}/pro/CLAUDE.local.md")
      end
    end

    context 'when the index row has a note after its name' do
      let(:name) { 'zoo.bob ⑂ pr' }
      let(:root_text) do
        "# Locals\n\n- zoo.bob ⑂ pr (every zoo.bob fork): " \
          "pr/CLAUDE.local.md\n"
      end

      it 'takes the indexed local' do
        expect(sut.path).to eq("#{home}/pr/CLAUDE.local.md")
      end
    end

    context 'when the index row has a placeholder in its name' do
      let(:name) { 'zoo.bob ⑂ 123' }
      let(:root_text) { "# Locals\n\n- zoo.bob ⑂ <pr>: pr/CLAUDE.local.md\n" }

      it 'takes the indexed local of the placeholder row' do
        expect(sut.path).to eq("#{home}/pr/CLAUDE.local.md")
      end
    end

    context 'when an exact row and a placeholder row both match' do
      let(:name) { 'zoo.bob ⑂ 123' }
      let(:root_text) do
        "# Locals\n\n- zoo.bob ⑂ <pr>: any/CLAUDE.local.md\n" \
          "- zoo.bob ⑂ 123: exact/CLAUDE.local.md\n"
      end

      it 'takes the exact row' do
        expect(sut.path).to eq("#{home}/exact/CLAUDE.local.md")
      end
    end

    it 'takes the root local of the home' do
      expect(sut.path).to eq(root)
    end

    context 'when the session has no name' do
      let(:name) { nil }

      it 'takes the root local of the home' do
        expect(sut.path).to eq(root)
      end
    end

    context 'when the root local indexes the session name' do
      let(:name) { 'nag' }
      let(:root_text) { "# Locals\n\n- nag: /fixture/nag/CLAUDE.local.md\n" }

      it 'takes the indexed local' do
        expect(sut.path).to eq('/fixture/nag/CLAUDE.local.md')
      end
    end

    context 'when the cwd is missing' do
      before { stub(File).realpath(home) { raise Errno::ENOENT } }

      it 'takes no path' do
        expect(sut.path).to be_nil
      end
    end

    context 'when the root local cannot be read' do
      let(:root_text) { 'x' }

      before { stub(File).read(root) { raise Errno::EACCES } }

      it 'takes the root local of the home' do
        expect(sut.path).to eq(root)
      end
    end

    context 'when the session is rec in its rec home' do
      let(:home) { '/fixture/rec' }
      let(:name) { 'rec' }
      let(:idol_file) { "#{home}/.claude/silos/rec/CLAUDE.local.md" }

      it 'takes the root local of the home' do
        expect(sut.path).to eq('/fixture/rec/CLAUDE.local.md')
      end
    end

    context 'when the session is the don of its dom home with a dude dir' do
      let(:home) { '/fixture/ghost' }
      let(:name) { 'el' }
      let(:don_text) { "| @el | don |\n" }

      before { stub(File).directory?("#{home}/.claude/silos/el") { true } }

      it 'takes the root local of the dom home' do
        expect(sut.path).to eq("#{home}/CLAUDE.local.md")
      end
    end

    context 'when the session is the don named in the header of its dom home' do
      let(:home) { '/fixture/elita' }
      let(:name) { 'elita' }
      let(:don_text) { "Dom:\n\nName: elita\nDesc: x\nDon: @elita\n" }

      before { stub(File).directory?("#{home}/.claude/silos/elita") { true } }

      it 'takes the root local of the dom home' do
        expect(sut.path).to eq("#{home}/CLAUDE.local.md")
      end
    end

    context 'when the don has a dotted sibling dude dir' do
      let(:home) { '/fixture/plum' }
      let(:name) { 'plum' }
      let(:don_text) { "| @plum | don |\n" }

      before do
        stub(File).directory?("#{home}/.claude/silos/plum") { true }
        stub(File).directory?("#{home}/.claude/silos/plum.kano") { true }
      end

      it 'takes the root local of the dom home' do
        expect(sut.path).to eq("#{home}/CLAUDE.local.md")
      end
    end

    context 'when the session is an idol with a dude dir and another don' do
      let(:name) { 'cupid0' }
      let(:don_text) { "| @el | don |\n" }

      before { stub(File).directory?("#{home}/.claude/silos/cupid0") { true } }

      it 'takes the missing local in the dude dir' do
        expect(sut.path).to eq("#{home}/.claude/silos/cupid0/CLAUDE.local.md")
      end
    end

    context 'when a listed dude is the don and its folder is elsewhere' do
      let(:home) { '/fixture/bay' }
      let(:name) { 'bay' }
      let(:elsewhere) { '/fixture/elsewhere' }
      let(:don_text) { "| @bay | don |\n" }
      let(:roster) do
        { 'bay' => { 'type' => 'core', 'dom' => 'bay', 'home' => elsewhere } }
      end
      let(:doms) { { 'bay' => { 'path' => '/fixture/dom/bay' } } }

      it 'takes the local of its folder, not the cwd' do
        expect(sut.path).to eq('/fixture/elsewhere/CLAUDE.local.md')
      end
    end

    context 'when the name is an idol with a local' do
      let(:name) { 'dude.kent' }
      let(:idol_file) { "#{home}/.claude/silos/kent/CLAUDE.local.md" }
      let(:idol_exists) { true }

      it 'takes the idol local under the home' do
        expect(sut.path).to eq(idol_file)
      end
    end

    context 'when the dotted name has a local under its full name' do
      let(:name) { 'plum.kano' }
      let(:idol_file) { "#{home}/.claude/silos/kano/CLAUDE.local.md" }
      let(:full_exists) { true }

      it 'takes the local under the full name' do
        expect(sut.path).to eq(full_file)
      end
    end

    context 'when the dotted name has only an idol local' do
      let(:name) { 'plum.kano' }
      let(:idol_file) { "#{home}/.claude/silos/kano/CLAUDE.local.md" }
      let(:idol_exists) { true }

      it 'takes the idol local under the home' do
        expect(sut.path).to eq(idol_file)
      end
    end

    context 'when the dotted name has a dude dir without a local' do
      let(:name) { 'plum.kano' }
      let(:full_dir_exists) { true }
      let(:root_text) { "rules\n" }

      it 'takes the missing local in the dude dir, not the root local' do
        expect(sut.path).to eq(full_file)
      end
    end

    context 'when a dom home has the dude dir under the user home' do
      let(:home) { '/fixture/dom' }
      let(:name) { 'code' }
      let(:user_dir) { '/user/.claude/silos/code' }

      before do
        stub(Dir).home { '/user' }
        stub(File).directory?(user_dir) { true }
      end

      it 'takes the local in the user dude dir' do
        expect(sut.path).to eq("#{user_dir}/CLAUDE.local.md")
      end
    end

    context 'when the name is an idol without a local' do
      let(:name) { 'dude.kent' }
      let(:kent_dir_exists) { false }
      let(:idol_file) { "#{home}/.claude/silos/kent/CLAUDE.local.md" }

      it 'takes the root local of the home' do
        expect(sut.path).to eq(root)
      end
    end

    context 'when the plain name has a local under its dude' do
      let(:name) { 'sonos' }
      let(:idol_file) { "#{home}/.claude/silos/sonos/CLAUDE.local.md" }
      let(:idol_exists) { true }

      it 'takes the local under the dude' do
        expect(sut.path).to eq(idol_file)
      end
    end

    context 'when a fork of an idol has an index row in the idol local' do
      let(:name) { 'rec.kent ⑂ fandango' }
      let(:kent_text) { "# Locals\n\n- fandango: x.md\n" }

      it 'takes the indexed local of the idol dude' do
        expect(sut.path).to eq("#{home}/.claude/silos/kent/x.md")
      end
    end

    context 'when the dom root indexes the bare fork of an idol fork' do
      let(:name) { 'rec.kent ⑂ fandango' }
      let(:root_text) { "# Locals\n\n- fandango: x\n" }

      it 'takes the fork local under the idol dude' do
        expect(sut.path).to eq(
          "#{home}/.claude/silos/kent/CLAUDE.local.fandango.md"
        )
      end
    end

    context 'when a dotted fork has the name of a plain fork of the home' do
      let(:home) { '/fixture/rec' }
      let(:name) { 'rec.benito ⑂ fandango' }
      let(:root_text) { "# Locals\n\n- fandango: fandango/CLAUDE.local.md\n" }

      before { stub(File).directory?("#{home}/.claude/silos/benito") { true } }

      it 'takes the fork local under the parent dude home' do
        expect(sut.path).to eq(
          "#{home}/.claude/silos/benito/CLAUDE.local.fandango.md"
        )
      end
    end

    context 'when a plain fork of the home has the same index row' do
      let(:home) { '/fixture/rec' }
      let(:name) { 'rec ⑂ fandango' }
      let(:root_text) { "# Locals\n\n- fandango: fandango/CLAUDE.local.md\n" }

      it 'takes the indexed local of the home' do
        expect(sut.path).to eq('/fixture/rec/fandango/CLAUDE.local.md')
      end
    end

    context 'when the name is a fork of an idol without an index row' do
      let(:name) { 'rec.kent ⑂ fandango' }
      let(:kent_fork) { "#{home}/.claude/silos/kent/CLAUDE.local.fandango.md" }

      it 'takes the fork local under the idol dude' do
        expect(sut.path).to eq(kent_fork)
      end
    end

    context 'when a dotted fork has no dude dir of its parent' do
      let(:name) { 'silo.kent ⑂ zim' }
      let(:kent_dir_exists) { false }

      it 'takes no path' do
        expect(sut.path).to be_nil
      end
    end

    context 'when a dotted fork has the full name row in the parent local' do
      let(:name) { 'silo.kent ⑂ zim' }
      let(:kent_text) do
        "# Locals\n\n- silo.kent ⑂ zim: zim/CLAUDE.local.md\n"
      end

      it 'takes the full name row' do
        expect(sut.path).to eq("#{home}/.claude/silos/kent/zim/CLAUDE.local.md")
      end
    end

    context 'when a dotted fork has a plain row in the parent local' do
      let(:name) { 'rec.kent ⑂ fandango' }
      let(:kent_text) do
        "# Locals\n\n- rec ⑂ fandango: wrong/CLAUDE.local.md\n"
      end
      let(:kent_fork) { "#{home}/.claude/silos/kent/CLAUDE.local.fandango.md" }

      it 'takes the fork local under the idol dude' do
        expect(sut.path).to eq(kent_fork)
      end
    end

    context 'when a dotted fork has an index row of plain words' do
      let(:name) { 'rec.kent ⑂ pro' }
      let(:kent_text) do
        "# Locals\n\n- pro: Pro work goes to the rec.kent ⑂ pro fork.\n"
      end
      let(:kent_pro) { "#{home}/.claude/silos/kent/CLAUDE.local.pro.md" }

      it 'takes the fork local under the idol dude' do
        expect(sut.path).to eq(kent_pro)
      end
    end

    context 'when a dotted fork has an index row of a path ending in md' do
      let(:name) { 'rec.kent ⑂ pro' }
      let(:kent_text) { "# Locals\n\n- pro: pro/CLAUDE.local.md\n" }
      let(:kent_pro_md) { "#{home}/.claude/silos/kent/pro/CLAUDE.local.md" }

      it 'takes the indexed local' do
        expect(sut.path).to eq(kent_pro_md)
      end
    end

    context 'when a dotted fork has an index row of a path not ending in md' do
      let(:name) { 'rec.kent ⑂ pro' }
      let(:kent_text) { "# Locals\n\n- pro: pro/notes.txt\n" }
      let(:kent_pro) { "#{home}/.claude/silos/kent/CLAUDE.local.pro.md" }

      it 'takes the fork local under the idol dude' do
        expect(sut.path).to eq(kent_pro)
      end
    end

    context 'when a plain fork has the full name row in the owner local' do
      let(:home) { '/fixture/rec' }
      let(:name) { 'pdd ⑂ fandango' }
      let(:pdd_root) { '/fixture/pdd/CLAUDE.local.md' }
      let(:pdd_text) do
        "# Locals\n\n- pdd ⑂ fandango: fandango/CLAUDE.local.md\n"
      end

      before do
        stub(File).exist?(pdd_root) { true }
        stub(File).read(pdd_root) { pdd_text }
      end

      it 'takes the full name row of the owner local' do
        expect(sut.path).to eq('/fixture/pdd/fandango/CLAUDE.local.md')
      end
    end

    context 'when a plain fork has the bare row in the owner local' do
      let(:home) { '/fixture/rec' }
      let(:name) { 'pdd ⑂ fandango' }
      let(:pdd_root) { '/fixture/pdd/CLAUDE.local.md' }

      before do
        stub(File).exist?(pdd_root) { true }
        stub(File).read(pdd_root) { "# Locals\n\n- fandango: x.md\n" }
      end

      it 'takes the bare row of the owner local' do
        expect(sut.path).to eq('/fixture/pdd/x.md')
      end
    end

    context 'when the owner local has the full name row and the bare row' do
      let(:home) { '/fixture/rec' }
      let(:name) { 'pdd ⑂ fandango' }
      let(:pdd_root) { '/fixture/pdd/CLAUDE.local.md' }

      let(:pdd_text) do
        "# Locals\n\n- pdd ⑂ fandango: a/CLAUDE.local.md\n" \
          "- fandango: b/CLAUDE.local.md\n"
      end

      before do
        stub(File).exist?(pdd_root) { true }
        stub(File).read(pdd_root) { pdd_text }
      end

      it 'takes the full name row over the bare row' do
        expect(sut.path).to eq('/fixture/pdd/a/CLAUDE.local.md')
      end
    end

    context 'when the plain fork parent keeps its local in the home' do
      let(:name) { 'pf ⑂ fandango' }
      let(:root_text) do
        "# pf local\n\n## Rulings\n\n# Locals\n\n" \
          "- pf ⑂ fandango: CLAUDE.local.fandango.md\n"
      end

      it 'is the home' do
        expect(sut.parent).to eq(home)
      end

      it 'takes the full name row of the home local' do
        expect(sut.path).to eq("#{home}/CLAUDE.local.fandango.md")
      end
    end

    context 'when the fork parent has no local and is not the home' do
      let(:name) { 'elle ⑂ local' }

      it 'takes no path' do
        expect(sut.path).to be_nil
      end
    end

    context 'when a plain fork is indexed' do
      let(:name) { 'silo ⑂ fandango' }
      let(:root_text) { "# Locals\n\n- fandango: fandango/CLAUDE.local.md\n" }

      it 'takes the indexed local' do
        expect(sut.path).to eq("#{home}/fandango/CLAUDE.local.md")
      end
    end

    context 'when the name has a fork' do
      let(:name) { 'silo ⑂ zim' }

      it 'takes the fork local in the home' do
        expect(sut.path).to eq("#{home}/CLAUDE.local.zim.md")
      end

      context 'when the root local indexes the fork' do
        let(:root_text) { "# Locals\n\n- zim: zim/CLAUDE.local.md\n" }

        it 'takes the indexed local, resolved against the home' do
          expect(sut.path).to eq("#{home}/zim/CLAUDE.local.md")
        end
      end

      context 'when the index lists another fork' do
        let(:root_text) { "# Locals\n\n- ash: ash/CLAUDE.local.md\n" }

        it 'takes the fork local in the home' do
          expect(sut.path).to eq("#{home}/CLAUDE.local.zim.md")
        end
      end

      context 'when the fork is listed outside the Locals heading' do
        let(:root_text) { "# Other\n\n- zim: zim/CLAUDE.local.md\n" }

        it 'takes the fork local in the home' do
          expect(sut.path).to eq("#{home}/CLAUDE.local.zim.md")
        end
      end

      context 'when the index is cut by a second level heading' do
        let(:root_text) do
          "# Locals\n\n- ash: ash/CLAUDE.local.md\n\n" \
            "## Notes\n\n- zim: zim/CLAUDE.local.md\n"
        end

        it 'takes the fork local in the home' do
          expect(sut.path).to eq("#{home}/CLAUDE.local.zim.md")
        end
      end

      context 'when the index is cut by a bare hash line' do
        let(:root_text) do
          "# Locals\n\n- ash: ash/CLAUDE.local.md\n#\n" \
            "- zim: zim/CLAUDE.local.md\n"
        end

        it 'takes the fork local in the home' do
          expect(sut.path).to eq("#{home}/CLAUDE.local.zim.md")
        end
      end

      context 'when the index key has a regex character' do
        let(:name) { 'silo ⑂ a.b' }
        let(:root_text) do
          "# Locals\n\n- aXb: wrong/CLAUDE.local.md\n" \
            "- a.b: right/CLAUDE.local.md\n"
        end

        it 'takes the row with the same key' do
          expect(sut.path).to eq("#{home}/right/CLAUDE.local.md")
        end
      end

      context 'when the index has the full fork name' do
        let(:root_text) { "# Locals\n\n- silo ⑂ zim: full/CLAUDE.local.md\n" }

        it 'takes the full name row' do
          expect(sut.path).to eq("#{home}/full/CLAUDE.local.md")
        end
      end

      context 'when the fork is listed under a heading after Locals' do
        let(:root_text) do
          "# Locals\n\n- ash: ash/CLAUDE.local.md\n\n" \
            "# Other\n\n- zim: zim/CLAUDE.local.md\n"
        end

        it 'takes the fork local in the home' do
          expect(sut.path).to eq("#{home}/CLAUDE.local.zim.md")
        end
      end
    end
  end
end
