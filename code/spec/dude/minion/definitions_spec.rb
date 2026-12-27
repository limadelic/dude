require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

describe Dude::Minion::Definitions do
  include RR::DSL

  let(:files) { Object.new }
  let(:cwd) { '/fixture/work' }
  let(:sut) { described_class.new('/fixture/.claude', cwd, files) }
  let(:home) { '/fixture/.claude/agents/walter.md' }
  let(:project) { '/fixture/work/.claude/agents/walter.md' }
  let(:found) { [] }
  let(:name) { 'walter' }
  let(:text) { sut.text(name) }

  before do
    stub(files).exist? { |path| found.include?(path) }
    stub(files).read(home) { 'of the home' }
    stub(files).read(project) { 'of the project' }
  end

  it('is empty with no file') { expect(text).to eq '' }

  context 'when the home has the file' do
    let(:found) { [home] }

    it('is the one of the home') { expect(text).to eq 'of the home' }

    context 'with no cwd' do
      let(:cwd) { nil }

      it('is still of the home') { expect(text).to eq 'of the home' }
    end

    context 'with no name' do
      let(:name) { nil }
      let(:found) { ['/fixture/.claude/agents/.md'] }

      it('is empty') { expect(text).to eq '' }
    end
  end

  context 'when the project has the file too' do
    let(:found) { [home, project] }

    it('is the one of the project') { expect(text).to eq 'of the project' }
  end

  context 'when the file cannot be read' do
    let(:name) { 'broken' }
    let(:broken) { '/fixture/.claude/agents/broken.md' }
    let(:found) { [broken] }

    before { stub(files).read(broken) { raise Errno::EISDIR } }

    it('is not known') { expect(text).to be_nil }
  end
end

describe Dude::Minion::Definitions, 'with the default files' do
  include RR::DSL

  let(:project) { '/w/.claude/agents/walter.md' }
  let(:text) { described_class.new('/h/.claude', '/w').text('walter') }

  before do
    mock(File).exist?(project) { true }
    mock(File).read(project) { 'of the project' }
  end

  it('is the file of the project') { expect(text).to eq 'of the project' }
end
