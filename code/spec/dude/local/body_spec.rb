require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/body'

describe Dude::Local::Body do
  include RR::DSL

  let(:sut) { described_class.new(path, verb) }
  let(:path) { '/home/CLAUDE.local.md' }
  let(:verb) { 'todo' }
  let(:text) { "# sprig\n\n## Todo\n\n- water\n\n## Rules\n\n- rule\n" }

  before do
    stub(Dude::Local::Text).read { text }
  end

  describe '#lines' do
    it 'holds the lines of the todo section, as written' do
      expect(sut.lines).to eq(["\n", "- water\n", "\n"])
    end

    context 'when the verb is rules' do
      let(:verb) { 'rules' }

      it 'holds the lines of the rules section' do
        expect(sut.lines).to eq(["\n", "- rule\n"])
      end
    end

    context 'when the file has no section for the verb' do
      let(:text) { "# sprig\n\n## Rules\n\n- rule\n" }

      it 'holds no lines' do
        expect(sut.lines).to eq([])
      end
    end

    context 'when the silo has no local' do
      let(:path) { nil }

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
end
