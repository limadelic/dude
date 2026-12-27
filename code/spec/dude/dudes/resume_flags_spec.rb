require_relative '../../../lib/dude/bin'
require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/resume_flags'

describe Dude::Dudes::ResumeFlags do
  include RR::DSL

  let(:home) { '/fixture/home/robin' }
  let(:known) { { 'robin' => { 'home' => home } } }
  let(:registry) do
    Object.new.tap { |roster| stub(roster).known_rows { known } }
  end
  let(:files) { ["#{home}/CLAUDE.md", "#{home}/CLAUDE.local.md"] }
  let(:disk) do
    Object.new.tap { |found| stub(found).file? { |file| files.include?(file) } }
  end
  let(:names) { %w[CLAUDE.md CLAUDE.local.md] }
  let(:local) { ['CLAUDE.local.md'] }
  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:skip) { '--dangerously-skip-permissions' }
  let(:skip_words) { [skip] }
  let(:skipper) { Object.new.tap { |flag| stub(flag).call { skip_words } } }
  let(:settings) { '{"hooks":{}}' }
  let(:hooked) { ['--settings', settings] }
  let(:hooked_skip) { ['--settings', settings, skip] }
  let(:settings_run) { described_class.settings('robin', registry) }
  let(:flags_run) do
    described_class.flags('robin', registry, session, skip: skipper)
  end
  let(:default_run) { described_class.flags('robin', registry, session) }
  let(:mode) { described_class.method(:mode_of) }

  before { stub(Dude::Dudes::Resume::Disk).new.with_no_args { disk } }

  context 'when both files are there' do
    before do
      mock(Dude::Dudes::Birth::Start).settings(home, names) { settings }
    end

    it('gives both hooks') { expect(settings_run).to eq(hooked) }
  end

  context 'when only the local file is there' do
    let(:files) { ["#{home}/CLAUDE.local.md"] }

    before do
      mock(Dude::Dudes::Birth::Start).settings(home, local) { settings }
    end

    it('gives the local hook') { expect(settings_run).to eq(hooked) }
  end

  context 'when no file is there' do
    let(:files) { [] }

    before { dont_allow(Dude::Dudes::Birth::Start).settings }

    it('gives no settings') { expect(settings_run).to eq([]) }
  end

  context 'when the dude is a fork with no home' do
    let(:known) { { 'robin' => { 'parent' => 'code', 'fork' => 'pomo' } } }

    before { dont_allow(Dude::Dudes::Birth::Start).settings }

    it('gives no settings') { expect(settings_run).to eq([]) }
  end

  context 'when the disk is not given' do
    before do
      mock(Dude::Dudes::Birth::Start).settings(home, names) { settings }
    end

    it('reads the files on the disk') { expect(settings_run).to eq(hooked) }
  end

  context 'when the settings and the skip flag are there' do
    before do
      mock(Dude::Dudes::Birth::Start).settings(home, names) { settings }
    end

    it('gives settings, then skip') { expect(flags_run).to eq(hooked_skip) }
  end

  context 'when no file is there and the skip flag is there' do
    let(:files) { [] }

    before { dont_allow(Dude::Dudes::Birth::Start).settings }

    it('gives the skip flag') { expect(flags_run).to eq([skip]) }
  end

  context 'when the skip flag is not there' do
    let(:skip_words) { [] }

    before do
      mock(Dude::Dudes::Birth::Start).settings(home, names) { settings }
    end

    it('gives the settings') { expect(flags_run).to eq(hooked) }
  end

  context 'when no file is there and no skip flag is there' do
    let(:files) { [] }
    let(:skip_words) { [] }

    before { dont_allow(Dude::Dudes::Birth::Start).settings }

    it('gives no flags') { expect(flags_run).to eq([]) }
  end

  context 'when the skip flag is not given' do
    before do
      stub(Dude::Dudes::Resume::SkipFlag).new(session) { skipper }
      mock(Dude::Dudes::Birth::Start).settings(home, names) { settings }
    end

    it('asks the skip flag') { expect(default_run).to eq(hooked_skip) }
  end

  {
    ['--permission-mode', 'bypassPermissions'] => 'bypassPermissions',
    ['--permission-mode=acceptEdits'] => 'acceptEdits',
    ['--name', 'robin'] => nil
  }.each do |words, wanted|
    it("reads #{wanted.inspect}") { expect(mode.call(words)).to eq(wanted) }
  end

  context 'when the roster is loaded' do
    let(:roster) { Object.new }

    before do
      mock(Dude::Transcript::DudeRegistry).new { roster }
      mock(roster).load
    end

    it('loads the roster') { expect(described_class.loaded).to eq(roster) }
  end
end
