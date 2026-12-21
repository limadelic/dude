require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/todo'

describe Dude::Local::Todo do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/home/CLAUDE.local.md' }
  let(:text) { "# sprig\n\n## Todo\n\n- water\n\n## Rules\n\n- rule\n" }

  before do
    stub(Dude::Local::Text).read { text }
  end

  describe '#lines' do
    it 'holds the lines of the todo section, as written' do
      expect(sut.lines).to eq(["\n", "- water\n", "\n"])
    end

    context 'when the file has no todo section' do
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
