require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/home'

describe Dude::Dudes::Home do
  include RR::DSL

  let(:sut) { described_class.new(folder, 'fig', 'robin') }
  let(:folder) { '/fixture/fig' }
  let(:path) { "#{folder}/.claude/dudes/robin" }
  let(:tmp) { '/fixture/tmp' }
  let(:files) { {} }
  let(:claude) { "You are robin, a solo of fig.\n" }

  before do
    stub(FileUtils).mkdir_p
    stub(FileUtils).mv
    stub(Dir).mktmpdir { tmp }
    stub(File).write { |file, text| files[file] = text }
  end

  describe 'path' do
    it 'is the dudes folder under the dom folder' do
      expect(sut.path).to eq(path)
    end

    it 'is the silos folder when only the silos home is on disk' do
      stub(File).exist?(anything) { false }
      stub(File).exist?("#{folder}/.claude/silos/robin") { true }
      expect(sut.path).to eq("#{folder}/.claude/silos/robin")
    end

    it 'is the dudes folder when the dudes home is on disk' do
      stub(File).exist?(anything) { false }
      stub(File).exist?("#{folder}/.claude/dudes/robin") { true }
      expect(sut.path).to eq("#{folder}/.claude/dudes/robin")
    end
  end

  describe 'make' do
    it 'makes the dudes folder with its parents' do
      mock(FileUtils).mkdir_p(path)
      sut.make
    end

    it 'writes the CLAUDE.md of the silo' do
      sut.make
      expect(files["#{path}/CLAUDE.md"]).to eq(claude)
    end

    it 'writes the CLAUDE.local.md of the silo' do
      sut.make
      expect(files["#{path}/CLAUDE.local.md"]).to eq("# robin\n")
    end
  end

  describe 'make with no dom' do
    let(:sut) { described_class.new(folder, nil, 'finch') }
    let(:path) { "#{folder}/.claude/dudes/finch" }

    it 'writes a CLAUDE.md that names the dude with no solo line' do
      sut.make
      expect(files["#{path}/CLAUDE.md"]).to eq("You are finch.\n")
    end
  end

  describe 'discard' do
    before do
      stub(sut).path { path }
      stub(File).exist?(path) { true }
      stub(Dir).empty? { false }
    end

    it 'moves the silo folder into a new temp folder' do
      mock(FileUtils).mv(path, tmp)
      sut.discard
    end

    it 'removes the dudes folder when nothing else is in it' do
      stub(Dir).empty? { true }
      mock(Dir).rmdir("#{folder}/.claude/dudes")
      sut.discard
    end

    it 'keeps the dudes folder when other dudes are in it' do
      dont_allow(Dir).rmdir
      sut.discard
    end

    it 'does nothing when the silo folder was never made' do
      stub(File).exist?(path) { false }
      dont_allow(FileUtils).mv
      expect { sut.discard }.not_to raise_error
    end
  end
end
