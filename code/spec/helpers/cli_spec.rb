require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'
require_relative '../../lib/dude/commit/tcr'
require_relative '../../lib/dude/launch/yolo'

describe Dude::Helpers::Cli do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:tcr_instance) { Object.new }
  let(:quit) { an_object_having_attributes(class: SystemExit, status: 1) }
  let(:done) { an_object_having_attributes(class: SystemExit, status: 0) }
  let(:usage) { output("Usage: dude FILTERS [COMMAND]\n").to_stderr }
  let(:usage_start) { output(/\AUsage: dude FILTERS \[COMMAND\]/).to_stderr }
  let(:pomo_error) { output(/\AERROR[^\n]*\nUsage[^\n]*\n\z/).to_stderr }
  let(:widgets) { "zulu\n  alpha.widget\n  beta.widget\n" }
  let(:no_bogus) { "failed: no dude named bogus\n" }
  let(:keys) { described_class.commands.keys }
  let(:parked) { Object.new }
  let(:agents) { Object.new }
  let(:words) { keys + described_class.map.keys }

  def run(*args) = expect { sut.invoke(*args) }

  def start(words) = expect { described_class.start(words) }

  def cli(words) = described_class.start(words)

  def no_disk
    stub(Dude::Dudes::Sleep::Parked).new { parked }
    stub(parked).read { {} }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { [] }
  end

  def rewrite(word)
    rule = Dude::Grammar::SwitchName
    rule.rewrite([word], Object.new, keys, described_class.typed)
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
    let(:dom_list) { Object.new }

    before do
      stub(Dude::Dom::List).new { dom_list }
      stub(dom_list).call { 'alpha 2' }
    end

    it('prints the dom list') { run(:doms).to output("alpha 2\n").to_stdout }
  end

  describe 'Thor usage errors' do
    before { no_disk }

    it('exits 1 with no deprecation warning') do
      start(%w[pomo extra]).to raise_error(quit).and pomo_error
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

  describe 'a command word that is no name' do
    before { dont_allow(Dude::Dudes::Lists::Known).new }

    %w[status_line help].each do |word|
      it("leaves #{word} as it is") { expect(rewrite(word)).to eq([word]) }
    end
  end

  describe 'the old status_line name' do
    let(:bar) { Object.new }

    before do
      mock(Dude::Display::Bar).new { bar }
      mock(bar).run([])
    end

    it('runs bar') { cli(%w[status_line]) }
  end

  describe 'ls' do
    let(:registry) { Object.new }
    let(:dude_list) { Object.new }

    before do
      stub(Dude::Helpers).registry { registry }
      stub(registry).doms { {} }
      stub(registry).roster { {} }
      stub(registry).removed_rows { {} }
      stub(registry).known { [] }
      stub(registry).removed { [] }
      stub(Dude::Dudes::Lists::List).new { dude_list }
      stub(dude_list).call { 'alpha' }
      no_disk
    end

    it('prints the dude list') { start(%w[ls]).to output("alpha\n").to_stdout }

    it('names the word that is no dude') do
      expect_refusal(no_bogus) { cli(%w[ls bogus]) }
    end
  end

  describe 'version' do
    it('prints only the number') do
      start(%w[version]).to output(/\A\d+\.\d+\.\d+\n\z/).to_stdout
    end
  end

  describe 'help' do
    it('adds the sentence lines after the Thor list') do
      start(%w[help]).to output(/Sentence: dude FILTERS \[COMMAND\]/).to_stdout
    end
  end

  describe 'dom' do
    let(:registry) { Object.new }
    let(:dom_list) { Object.new }

    before do
      stub(Dude::Helpers).registry { registry }
      stub(registry).roster { {} }
      stub(registry).removed_rows { {} }
      stub(Dude::Dom::List).new { dom_list }
      stub(dom_list).call { 'alpha 2' }
    end

    it('lists the doms for a bare dom') do
      start(%w[dom]).to output("alpha 2\n").to_stdout
    end
  end

  describe 'ls with a glob' do
    let(:registry) { Object.new }
    let(:store) { Object.new }
    let(:agents) { Object.new }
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
      stub(Dude::Helpers).registry { registry }
      stub(registry).doms { {} }
      stub(registry).all_doms { {} }
      stub(registry).roster { roster }
      stub(registry).removed_rows { {} }
      stub(registry).plain_roster { roster }
      stub(registry).parentage { parentage }
      stub(registry).removed { [] }
      stub(Dude::Dom::Store).new { store }
      stub(store).load { [{ 'name' => 'zulu' }] }
      stub(store).path_of { '/nowhere/zulu' }
      stub(Dude::Loops::Agents).new { agents }
      stub(agents).rows('--all') { live }
      stub(Dude::Job::Reader).new { jobs }
      stub(jobs).call { [] }
    end

    it('prints only the rows that match the glob') do
      start(%w[ls *widget]).to output(widgets).to_stdout
    end
  end

  describe 'commands' do
    it('has no compact command') { expect(words).not_to include('compact') }
  end
end
