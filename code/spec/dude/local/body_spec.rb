require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/body'
require_relative '../../../lib/dude/helpers/cli'

describe Dude::Local::Body do
  include RR::DSL

  let(:sut) { described_class.new(path, verb) }
  let(:path) { '/home/CLAUDE.local.md' }
  let(:verb) { 'todo' }
  let(:text) { "# sprig\n\n## Todo\n\n- water\n\n## Rules\n\n- rule\n" }

  describe '.words' do
    let(:words) { described_class.words }
    let(:commands) { Dude::Helpers::Cli.all_commands.keys }

    it 'takes a made up title as a command word' do
      expect(described_class.words(['Ideas'])).to include('ideas')
    end

    it 'has riley, plans and locals from the template' do
      expect(words).to include('riley', 'plans', 'locals')
    end

    it 'has no word that is a filter' do
      expect(words & Dude::Grammar::Sentence::FILTERS.keys).to eq([])
    end

    it 'has no word that is a Thor command' do
      expect(words & commands).to eq([])
    end
  end

  describe '#lines' do
    before { mock(Dude::Local::Text).read(path) { text } }

    it 'holds the lines of the todo section without the blank ends' do
      expect(sut.lines).to eq(["- water\n"])
    end

    context 'when the verb is the alias todos' do
      let(:verb) { 'todos' }

      it 'holds the lines of the todo section' do
        expect(sut.lines).to eq(["- water\n"])
      end
    end

    context 'when the verb is rules' do
      let(:verb) { 'rules' }

      it 'holds the lines of the rules section' do
        expect(sut.lines).to eq(["- rule\n"])
      end
    end

    context 'when the verb is in another case' do
      let(:verb) { 'TODO' }

      it 'holds the lines of the todo section' do
        expect(sut.lines).to eq(["- water\n"])
      end
    end

    context 'when the file has no section for the verb' do
      let(:text) { "# sprig\n\n## Rules\n\n- rule\n" }

      it 'holds no lines' do
        expect(sut.lines).to eq([])
      end
    end

    context 'when a level three heading is in the section' do
      let(:text) { "## Todo\n- a\n### Sub\n- b\n" }

      it 'keeps the level three heading' do
        expect(sut.lines).to eq(["- a\n", "### Sub\n", "- b\n"])
      end
    end

    context 'when a level one heading ends the section' do
      let(:text) { "## Todo\n- a\n# Top\n- b\n" }

      it 'stops at the level one heading' do
        expect(sut.lines).to eq(["- a\n"])
      end
    end
  end

  describe '#lines with no local' do
    let(:path) { nil }

    before { dont_allow(Dude::Local::Text).read }

    it 'holds no lines' do
      expect(sut.lines).to eq([])
    end
  end
end
