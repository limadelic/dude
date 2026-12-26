require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'
require_relative '../../lib/dude/pubs/tcr'
require_relative '../../lib/dude/news/news'
require_relative '../../lib/dude/pubs/alley_pr'
require_relative '../../lib/dude/yolo'

describe Dude::Helpers::Cli do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:tcr_instance) { Object.new }
  let(:dude) { Object.new }
  let(:dudes) { Object.new }
  let(:pub_instance) { Object.new }

  describe '#tcr' do
    before do
      stub(Dude::Pubs::Tcr).new { tcr_instance }
      stub(tcr_instance).run { true }
    end

    it 'exits with code 0 on success' do
      expect { sut.invoke(:tcr, %w[file.rb]) }.to(
        raise_error(SystemExit) do |error|
          expect(error.status).to eq(0)
        end
      )
    end

    context 'when the run fails' do
      before { stub(tcr_instance).run { false } }

      it 'exits with code 1 on failure' do
        expect { sut.invoke(:tcr, %w[file.rb]) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end
    end

    context 'when given files' do
      let(:files) { %w[lib/foo.rb] }

      before { mock(Dude::Pubs::Tcr).new(files) { tcr_instance } }

      it 'passes files to Tcr' do
        expect { sut.invoke(:tcr, files) }.to raise_error(SystemExit)
      end
    end
  end

  describe '#reply' do
    before do
      stub(Dude::Pubs::Dudes).new { dudes }
      stub(dudes).current { dude }
    end

    context 'when a dude is running' do
      before { mock(dude).reply(to: 'sender', msg: 'hello back') }

      it 'calls reply on current dude with to and msg' do
        sut.invoke(:reply, ['sender', 'hello back'])
      end
    end

    context 'when no dude is running' do
      before { stub(dudes).current { nil } }

      it 'raises error when no dude is running' do
        expect { sut.invoke(:reply, ['sender', 'hello']) }.to raise_error(
          'No dude running'
        )
      end
    end
  end

  describe '#pub' do
    before do
      stub(Dude::Pubs::Pub).new { pub_instance }
      stub(Dir).pwd { '/proj' }
      stub(pub_instance).pub { 'myicon' }
    end

    context 'when Pub is created for the working directory' do
      before { mock(Dude::Pubs::Pub).new(target: '/proj') { pub_instance } }

      it 'calls Pub.new with current working directory' do
        sut.invoke(:pub, ['myicon'])
      end
    end

    context 'when a name is given' do
      before { mock(pub_instance).pub('/proj', 'myicon') { 'myicon' } }

      it 'calls pub method with name argument' do
        sut.invoke(:pub, ['myicon'])
      end
    end

    it 'prints the returned name' do
      expect { sut.invoke(:pub, ['myicon']) }.to output("myicon\n").to_stdout
    end

    context 'when no name is given' do
      before { mock(pub_instance).pub('/proj', nil) { '/proj' } }

      it 'uses nil as default name' do
        sut.invoke(:pub, [])
      end
    end
  end

  describe '#doms' do
    let(:dom_list) { Object.new }

    before do
      stub(Dude::Dom::List).new { dom_list }
      stub(dom_list).call { 'alpha 2' }
    end

    it 'prints the dom list' do
      expect { sut.invoke(:doms) }.to output("alpha 2\n").to_stdout
    end
  end

  describe 'Thor usage errors' do
    it 'exits 1 with no deprecation warning' do
      expect do
        expect { described_class.start(%w[pomo extra]) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end.to output(/\AERROR[^\n]*\nUsage[^\n]*\n\z/).to_stderr
    end

    it 'shows the sentence usage for words that are no command or filter' do
      [%w[-gecko], %w[hi there]].each do |words|
        expect do
          expect { described_class.start(words) }.to(
            raise_error(SystemExit) do |error|
              expect(error.status).to eq(1)
            end
          )
        end.to output(/\AUsage: dude FILTERS \[COMMAND\]/).to_stderr
      end
    end
  end

  describe 'a word with dashes' do
    it 'gives the usage, exits 1 and sends no message' do
      dont_allow(Dude::Helpers::SentenceCommand).new
      %w[ls on dew].each do |word|
        expect do
          expect { described_class.start([word, '--help']) }.to(
            raise_error(SystemExit) do |error|
              expect(error.status).to eq(1)
            end
          )
        end.to output("Usage: dude FILTERS [COMMAND]\n").to_stderr
      end
    end
  end

  describe 'yolo' do
    it 'takes nothing after it and does not start' do
      dont_allow(Dude::Yolo).new
      expect do
        expect { described_class.start(%w[yolo opus]) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end.to output("Usage: dude FILTERS [COMMAND]\n").to_stderr
    end
  end

  describe 'a command word that is no name' do
    it 'asks claude for no names' do
      dont_allow(Dude::Dudes::Known).new
      cli = described_class
      [%w[status_line], %w[alley-pr], %w[help]].each do |words|
        args = [words, Dude::Helpers.registry, cli.commands.keys, cli.typed]
        expect(Dude::SwitchName.rewrite(*args)).to eq(words)
      end
    end
  end

  describe 'the old status_line name' do
    it 'runs bar' do
      bar = Object.new
      mock(Dude::Bar).new { bar }
      mock(bar).run([])

      described_class.start(%w[status_line])
    end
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
      stub(Dude::Dudes::List).new { dude_list }
      stub(dude_list).call { 'alpha' }
    end

    it 'prints the dude list' do
      expect { described_class.start(%w[ls]) }.to output("alpha\n").to_stdout
    end

    it 'names the word that is no dude' do
      expect do
        expect { described_class.start(%w[ls bogus]) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end.to output("no dude named bogus\n").to_stderr
    end
  end

  describe 'version' do
    it 'prints only the number' do
      expect { described_class.start(%w[version]) }
        .to output(/\A\d+\.\d+\.\d+\n\z/).to_stdout
    end
  end

  describe 'help' do
    it 'adds the sentence lines after the Thor list' do
      expect { described_class.start(%w[help]) }
        .to output(/Sentence: dude FILTERS \[COMMAND\]/).to_stdout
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

    it 'lists the doms for a bare dom' do
      expect { described_class.start(%w[dom]) }.to output("alpha 2\n").to_stdout
    end
  end

  describe 'ls with a glob' do
    let(:registry) { Object.new }
    let(:store) { Object.new }
    let(:agents) { Object.new }
    let(:jobs) { Object.new }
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
      stub(registry).removed { [] }
      stub(Dude::Dom::Store).new { store }
      stub(store).load { [{ 'name' => 'zulu' }] }
      stub(store).path_of { '/nowhere/zulu' }
      stub(Dude::Loops::Agents).new { agents }
      stub(agents).rows('--all') { live }
      stub(Dude::Job::Reader).new { jobs }
      stub(jobs).call { [] }
    end

    it 'prints only the rows that match the glob' do
      expect { described_class.start(%w[ls *widget]) }
        .to output("zulu\n  alpha.widget\n  beta.widget\n").to_stdout
    end
  end

  describe 'news' do
    let(:news) { Object.new }

    it 'gives the default limit of 5 to the list' do
      mock(Dude::News::News).new(limit: 5) { news }
      mock(news).run
      described_class.start(%w[news])
    end

    it 'gives the number after news as the limit' do
      mock(Dude::News::News).new(limit: 3) { news }
      mock(news).run
      described_class.start(%w[news 3])
    end

    it 'takes a number and gives the usage for a word' do
      dont_allow(Dude::News::News).new
      expect do
        expect { described_class.start(%w[news gecko]) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end.to output("Usage: dude FILTERS [COMMAND]\n").to_stderr
    end

    it 'gives the usage for dashes' do
      dont_allow(Dude::News::News).new
      expect do
        expect { described_class.start(%w[news --limit 3]) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end.to output("Usage: dude FILTERS [COMMAND]\n").to_stderr
    end
  end

  describe 'alley-pr' do
    let(:alley) { Object.new }

    it 'prints what the class returns' do
      stub(Dude::Pubs::AlleyPr).new { alley }
      stub(alley).execute { 'https://github.com/BuildBot/dude/pull/1' }
      expect { described_class.start(%w[alley-pr]) }
        .to output("https://github.com/BuildBot/dude/pull/1\n").to_stdout
    end

    it 'prints the message of an error the class raises' do
      stub(Dude::Pubs::AlleyPr).new { alley }
      stub(alley).execute { raise 'No PR found' }
      expect { described_class.start(%w[alley-pr]) }
        .to output("No PR found\n").to_stdout
    end
  end

  describe 'commands' do
    it 'has no compact command' do
      expect(described_class.commands.keys).not_to include('compact')
    end
  end
end
