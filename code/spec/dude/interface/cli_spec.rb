require_relative '../../spec_helper'
require_relative '../../../lib/dude/interface/cli'
require_relative '../../examples/local_words'
require_relative '../../../lib/dude/start/commit/tcr'
require_relative '../../../lib/dude/start/guide'
require_relative '../../../lib/dude/start/yolo'
require_relative '../../../lib/dude/dudes/roster/listener'

module Dude
  module Interface
    describe Cli do
      let(:sut) { described_class.new }
      let(:tcr_instance) { Object.new }
      let(:quit) { an_object_having_attributes(class: SystemExit, status: 1) }
      let(:done) { an_object_having_attributes(class: SystemExit, status: 0) }
      let(:pomo_unknown) do
        "pomo does not know extra\n" \
        "Usage: dude pomo [work|break|long break] [-sound] [-msg]"
      end
      let(:widgets) { "zulu\n  alpha.widget\n  beta.widget" }
      let(:no_bogus) { "no dude named bogus\n" }
      let(:usage_text) { 'Usage: dude FILTERS [COMMAND]' }
      let(:keys) { described_class.commands.keys }
      let(:command_list) { keys + described_class.map.keys }
      let(:help_text) { /Sentence: dude FILTERS \[COMMAND\]/ }
      let(:roster) { {} }
      let(:dom_list) { Object.new }
      let(:parked) { Object.new }
      let(:agents) { Object.new }
      let(:live) { [] }

      before do
        stub(Registry::LOADED).doms { {} }
        stub(Registry::LOADED).roster { roster }
        stub(Registry::LOADED).removed_rows { {} }
        stub(Registry::LOADED).known { [] }
        stub(Registry::LOADED).removed { [] }
        stub(Dudes::Roster::Listener).hear
        stub(Dudes::Dom::List).new { dom_list }
        stub(dom_list).call { 'alpha 2' }
        stub(Dudes::Sleep::Parked).new { parked }
        stub(parked).read { {} }
        stub(Claude::Agents).new { agents }
        stub(agents).rows('--all') { live }
      end

      def run(*args) = expect { sut.invoke(*args) }

      def start(words) = expect { described_class.start(words) }

      context 'when a command starts' do
        before do
          mock(Dudes::Roster::Listener).hear(**described_class::HEARD)
        end

        it('hears the local') { start(%w[pomo extra]).to raise_error(quit) }
      end

      def cli(words)
        described_class.start(words)
      rescue Refusal
        raise
      rescue SystemExit => e
        raise "unexpected exit #{e.status} for #{words.join(' ')}"
      end

      def rewrite(word)
        rule = Grammar::Names::SwitchName
        rule.rewrite([word], Object.new, keys, described_class.typed, [])
      end

      def mock_usage
        mock(Terminal).warn(usage_text)
        mock(Terminal).exit(1) { raise SystemExit.new(1) }
      end

      def mock_abort(message)
        mock(Terminal).abort(message) { raise SystemExit.new(1) }
      end

      describe '#tcr' do
        before do
          stub(Start::Commit::Tcr).new { tcr_instance }
          stub(tcr_instance).run { true }
        end

        it('exits 0 on success') { run(:tcr, %w[file.rb]).to raise_error(done) }

        context 'when the run fails' do
          before { stub(tcr_instance).run { false } }

          it('exits 1 on failure') do
            run(:tcr, %w[file.rb]).to raise_error(quit)
          end
        end
      end

      describe 'tcr with files' do
        let(:files) { %w[lib/foo.rb] }

        before do
          mock(Start::Commit::Tcr).new(files) { tcr_instance }
          stub(tcr_instance).run { true }
        end

        it('passes files to Tcr') do
          run(:tcr, files).to raise_error(SystemExit)
        end
      end

      describe '#doms' do
        before { mock(Terminal).puts('alpha 2') }

        it('prints the dom list') { cli(%w[doms]) }
      end

      describe '#set' do
        before { mock_abort(usage_text) }

        it('gives usage') { run(:set, %w[task]).to raise_error(quit) }
      end

      describe 'Thor usage errors' do
        context 'when pomo gets an unknown word' do
          before { mock_abort(pomo_unknown) }

          it('exits 1 with no deprecation warning') do
            start(%w[pomo extra]).to raise_error(quit)
          end
        end

        [
          %w[-gecko], %w[alley-pr]
        ].each do |words|
          context "when the words are #{words.join(' ')}" do
            before { mock_usage }

            it("shows the sentence usage for #{words.join(' ')}") do
              start(words).to raise_error(quit)
            end
          end
        end
      end

      describe 'a word with dashes' do
        before do
          dont_allow(Grammar::Entry::SentenceCommand).new
          mock_usage
        end

        %w[ls on dew].each do |word|
          it("gives the usage for #{word} --help") do
            start([word, '--help']).to raise_error(quit)
          end
        end
      end

      describe 'yolo' do
        before do
          dont_allow(Start::Yolo).new
          mock_abort(usage_text)
        end

        it('takes nothing after it and does not start') do
          start(%w[yolo opus]).to raise_error(quit)
        end
      end

      describe 'guide' do
        before do
          dont_allow(Start::Guide).new
          mock_abort(usage_text)
        end

        it('takes nothing after it and does not start') do
          start(%w[guide opus]).to raise_error(quit)
        end
      end

      describe 'yolo alone' do
        before { mock(Start::Yolo).new.mock!.run }

        it('starts yolo') { cli(%w[yolo]) }
      end

      describe 'guide alone' do
        before { mock(Start::Guide).new.mock!.run }

        it('opens the guide') { cli(%w[guide]) }
      end

      describe 'a NoDude from a command' do
        let(:known) { Object.new }
        let(:yes) { Object.new }

        let(:yolo) { Nobody::YOLO }
        let(:named) { 'no dude named walter' }
        let(:error) { Dudes::NoDude }
        let(:run_on) { described_class.start(%w[on]) }

        before do
          stub(Grammar::Entry::SentenceCommand)
            .new { raise Dudes::NoDude, named }
          stub(Dudes::Lists::Known).new(Registry::LOADED) { known }
        end

        context 'when there is no dude at all' do
          before do
            stub(known).names { [] }
            stub(known).removed { [] }
            stub(Claude::Settings::Yes).new { yes }
            stub(yes).yes? { false }
          end

          it('says yolo') { expect { run_on }.to raise_error(Refusal, yolo) }
        end

        context 'when a dude is named' do
          before { stub(known).names { ['walter'] } }

          it('raises it') { expect { run_on }.to raise_error(error, named) }
        end
      end

      describe 'a bare name no dude has' do
        before { stub(Registry::LOADED).known { ['walter'] } }

        let(:fresh) do
          'no dude named kiwi, type: dude new kiwi, ' \
            "or dude help for the commands\n"
        end

        it('says what to type') { must_refuse(fresh) { cli(%w[kiwi]) } }
      end

      describe 'a wrong form' do
        before { mock_usage }

        it('gives usage') { start(%w[rm @a b]).to raise_error(quit) }
      end

      describe 'a name that is a dom' do
        before do
          stub(Registry::LOADED).doms { { 'fig' => Object.new } }
          mock_usage
        end

        it('gives the usage for fig') do
          start(%w[fig]).to raise_error(quit)
        end
      end

      describe 'a short form of help' do
        before { mock_usage }

        it('gives the usage for hel xyz') do
          start(%w[hel xyz]).to raise_error(quit)
        end
      end

      describe 'a command word that is no name' do
        before { dont_allow(Dudes::Lists::Known).new }

        %w[status_line help].each do |word|
          it("leaves #{word} as it is") do
            expect(rewrite(word)).to eq([word])
          end
        end
      end

      describe 'the old status_line name' do
        let(:bar) { Object.new }

        before do
          mock(Bar).new { bar }
          mock(bar).run([])
        end

        it('runs bar') { cli(%w[status_line]) }
      end

      describe 'ls' do
        let(:dude_list) { Object.new }
        before do
          stub(Dudes::Lists::NumberedList).new { dude_list }
          stub(dude_list).call { 'alpha' }
        end

        context 'when the dudes are listed' do
          before { mock(Terminal).puts('alpha') }

          it('prints the dude list') { cli(%w[ls]) }
        end

        it('says to start with yolo when there is no dude at all') do
          must_refuse("#{Nobody::YOLO}\n") { cli(%w[ls bogus]) }
        end
      end

      describe 'version' do
        before do
          stub(Start::Gems).version { '0.2.7' }
          mock(Terminal).puts('0.2.7')
        end

        it('prints only the number') { cli(%w[version]) }
      end

      describe 'update' do
        before { mock(Start::Update).new.mock!.run }

        it('runs the update') { cli(%w[update]) }
      end

      describe 'hdd' do
        before { mock(Cli::Hdd).new.mock!.run }

        it('runs the report') { cli(%w[hdd]) }
      end

      describe 'help' do
        let(:shown) { expect { cli(%w[help]) } }

        it('adds the sentence lines') do
          shown.to output(help_text).to_stdout
        end
      end

      describe 'dom' do
        before { mock(Terminal).puts('alpha 2') }

        it('lists the doms for a bare dom') { cli(%w[dom]) }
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
          stub(Registry::LOADED).all_doms { {} }
          stub(Registry::LOADED).roster { roster }
          stub(Registry::LOADED).known_rows { roster }
          stub(Registry::LOADED).parentage { parentage }
          stub(Dudes::Dom::Store).new { store }
          stub(store).load { [{ 'name' => 'zulu' }] }
          stub(store).path_of { '/nowhere/zulu' }
          stub(Claude::Job::Reader).new { jobs }
          stub(jobs).call { [] }
          mock(Terminal).puts(widgets)
        end

        it('prints only the rows that match the glob') do
          cli(%w[ls *widget])
        end
      end

      describe 'commands' do
        let(:all_keys) { described_class.all_commands.keys }

        it('has no compact command') do
          expect(command_list).not_to include('compact')
        end

        it('has no command word') do
          expect(LOCAL_WORDS & all_keys).to eq([])
        end
      end
    end
  end
end
