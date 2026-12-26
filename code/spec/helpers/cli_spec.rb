require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'
require_relative '../../lib/dude/commit/tcr'
require_relative '../../lib/dude/launch/yolo'

describe Dude::Helpers::Cli do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:tcr_instance) { Object.new }

  describe '#tcr' do
    before do
      stub(Dude::Commit::Tcr).new { tcr_instance }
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

      before { mock(Dude::Commit::Tcr).new(files) { tcr_instance } }

      it 'passes files to Tcr' do
        expect { sut.invoke(:tcr, files) }.to raise_error(SystemExit)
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
      [%w[-gecko], %w[hi there], %w[alley-pr], %w[background_tasks]]
        .each do |words|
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
      dont_allow(Dude::Helpers::Entry::SentenceCommand).new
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
      dont_allow(Dude::Launch::Yolo).new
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
      dont_allow(Dude::Dudes::Lists::Known).new
      cli = described_class
      [%w[status_line], %w[help]].each do |words|
        args = [words, Dude::Helpers.registry, cli.commands.keys, cli.typed]
        expect(Dude::Grammar::SwitchName.rewrite(*args)).to eq(words)
      end
    end
  end

  describe 'the old status_line name' do
    it 'runs bar' do
      bar = Object.new
      mock(Dude::Display::Bar).new { bar }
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
      stub(Dude::Dudes::Lists::List).new { dude_list }
      stub(dude_list).call { 'alpha' }
    end

    it 'prints the dude list' do
      expect { described_class.start(%w[ls]) }.to output("alpha\n").to_stdout
    end

    it 'names the word that is no dude' do
      expect_refusal("failed: no dude named bogus\n") do
        described_class.start(%w[ls bogus])
      end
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
      stub(registry).parentage { Dude::Dudes::Parentage.new(roster) }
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

  describe 'commands' do
    it 'has no compact command' do
      expect(described_class.commands.keys).not_to include('compact')
    end
  end
end
