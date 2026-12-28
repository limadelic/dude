require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'
require_relative '../examples/local_words'
require_relative '../../lib/dude/commit/tcr'
require_relative '../../lib/dude/launch/guide'
require_relative '../../lib/dude/launch/yolo'

describe Dude::Helpers::Cli do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:tcr_instance) { Object.new }
  let(:quit) { an_object_having_attributes(class: SystemExit, status: 1) }
  let(:done) { an_object_having_attributes(class: SystemExit, status: 0) }
  let(:usage) { output("Usage: dude FILTERS [COMMAND]\n").to_stderr }
  let(:usage_start) { output(/\AUsage: dude FILTERS \[COMMAND\]/).to_stderr }
  let(:pomo_unknown) do
    output(
      "failed: pomo does not know extra\n" \
      "Usage: dude pomo [work|break|long break] [-sound] [-msg]\n"
    ).to_stderr
  end
  let(:widgets) { "zulu\n  alpha.widget\n  beta.widget\n" }
  let(:no_bogus) { "failed: no dude named bogus\n" }
  let(:keys) { described_class.commands.keys }
  let(:command_list) { keys + described_class.map.keys }
  let(:help_text) { /Sentence: dude FILTERS \[COMMAND\]/ }
  let(:registry) { Object.new }
  let(:roster) { {} }
  let(:dom_list) { Object.new }
  let(:parked) { Object.new }
  let(:agents) { Object.new }
  let(:live) { [] }

  before do
    stub(Dude::Helpers).registry { registry }
    stub(registry).doms { {} }
    stub(registry).roster { roster }
    stub(registry).removed_rows { {} }
    stub(registry).known { [] }
    stub(registry).removed { [] }
    stub(Dude::Dom::List).new { dom_list }
    stub(dom_list).call { 'alpha 2' }
    stub(Dude::Dudes::Sleep::Parked).new { parked }
    stub(parked).read { {} }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { live }
  end

  def run(*args) = expect { sut.invoke(*args) }

  def start(words) = expect { described_class.start(words) }

  def cli(words)
    described_class.start(words)
  rescue Dude::Refusal
    raise
  rescue SystemExit => e
    raise "unexpected exit #{e.status} for #{words.join(' ')}"
  end

  def rewrite(word)
    rule = Dude::Grammar::SwitchName
    rule.rewrite([word], Object.new, keys, described_class.typed, [])
  end

  describe '#tcr' do
    before do
      stub(Dude::Commit::Tcr).new { tcr_instance }
      stub(tcr_instance).run { true }
    end

    it('exits 0 on success') { run(:tcr, %w[file.rb]).to raise_error(done) }

    context 'when the run fails' do
      before { stub(tcr_instance).run { false } }

      it('exits 1 on failure') { run(:tcr, %w[file.rb]).to raise_error(quit) }
    end
  end

  describe 'tcr with files' do
    let(:files) { %w[lib/foo.rb] }

    before do
      mock(Dude::Commit::Tcr).new(files) { tcr_instance }
      stub(tcr_instance).run { true }
    end

    it('passes files to Tcr') { run(:tcr, files).to raise_error(SystemExit) }
  end

  describe '#doms' do
    let(:shown) { expect { cli(%w[doms]) } }

    it('prints the dom list') { shown.to output("alpha 2\n").to_stdout }
  end

  describe '#edit' do
    it('gives usage') { run(:edit, %w[task]).to raise_error(quit).and usage }
  end

  describe 'Thor usage errors' do
    it('exits 1 with no deprecation warning') do
      start(%w[pomo extra]).to raise_error(quit).and pomo_unknown
    end

    [
      %w[-gecko], %w[hi there], %w[alley-pr], %w[background_tasks]
    ].each do |words|
      it("shows the sentence usage for #{words.join(' ')}") do
        start(words).to raise_error(quit).and usage_start
      end
    end
  end

  describe 'a word with dashes' do
    before { dont_allow(Dude::Helpers::Entry::SentenceCommand).new }

    %w[ls on dew].each do |word|
      it("gives the usage for #{word} --help") do
        start([word, '--help']).to raise_error(quit).and usage
      end
    end
  end

  describe 'yolo' do
    before { dont_allow(Dude::Launch::Yolo).new }

    it('takes nothing after it and does not start') do
      start(%w[yolo opus]).to raise_error(quit).and usage
    end
  end

  describe 'guide' do
    before { dont_allow(Dude::Launch::Guide).new }

    it('takes nothing after it and does not start') do
      start(%w[guide opus]).to raise_error(quit).and usage
    end
  end

  describe 'a command word that is no name' do
    before { dont_allow(Dude::Dudes::Lists::Known).new }

    %w[status_line help].each do |word|
      it("leaves #{word} as it is") { expect(rewrite(word)).to eq([word]) }
    end
  end

  describe 'the old status_line name' do
    let(:bar) { Object.new }

    before do
      mock(Dude::Bar).new { bar }
      mock(bar).run([])
    end

    it('runs bar') { cli(%w[status_line]) }
  end

  describe 'ls' do
    let(:dude_list) { Object.new }

    before do
      stub(Dude::Dudes::Lists::List).new { dude_list }
      stub(dude_list).call { 'alpha' }
    end

    it('prints the dude list') do
      expect { cli(%w[ls]) }.to output("alpha\n").to_stdout
    end

    it('names the word that is no dude') do
      must_refuse(no_bogus) { cli(%w[ls bogus]) }
    end
  end

  describe 'version' do
    it('prints only the number') do
      expect { cli(%w[version]) }.to output(/\A\d+\.\d+\.\d+\n\z/).to_stdout
    end
  end

  describe 'hdd' do
    before { mock(Dude::Disk::Hdd).new.mock!.run }

    it('runs the report') { cli(%w[hdd]) }
  end

  describe 'help' do
    let(:shown) { expect { cli(%w[help]) } }

    it('adds the sentence lines') { shown.to output(help_text).to_stdout }
  end

  describe 'dom' do
    it('lists the doms for a bare dom') do
      expect { cli(%w[dom]) }.to output("alpha 2\n").to_stdout
    end
  end

  describe 'ls with a glob' do
    let(:store) { Object.new }
    let(:jobs) { Object.new }
    let(:parentage) { Object.new }
    let(:roster) do
      {
        'alpha.widget' => { 'type' => 'widget', 'dom' => 'zulu' },
        'beta.widget' => { 'type' => 'widget', 'dom' => 'zulu' },
        'gamma' => { 'type' => 'solo', 'dom' => 'zulu' }
      }
    end
    let(:live) do
      [
        { 'name' => 'alpha.widget', 'sessionId' => 'a1' },
        { 'name' => 'beta.widget', 'sessionId' => 'b2' },
        { 'name' => 'gamma', 'sessionId' => 'g3' }
      ]
    end

    before do
      stub(registry).all_doms { {} }
      stub(registry).plain_roster { roster }
      stub(registry).parentage { parentage }
      stub(Dude::Dom::Store).new { store }
      stub(store).load { [{ 'name' => 'zulu' }] }
      stub(store).path_of { '/nowhere/zulu' }
      stub(Dude::Job::Reader).new { jobs }
      stub(jobs).call { [] }
    end

    it('prints only the rows that match the glob') do
      expect { cli(%w[ls *widget]) }.to output(widgets).to_stdout
    end
  end

  describe 'commands' do
    let(:all_keys) { described_class.all_commands.keys }

    it('has no compact command') do
      expect(command_list).not_to include('compact')
    end

    it('has no command word') { expect(LOCAL_WORDS & all_keys).to eq([]) }
  end
end
