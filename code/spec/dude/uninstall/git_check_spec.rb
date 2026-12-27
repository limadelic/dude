require_relative '../../spec_helper'
require 'dude/uninstall/git_check'

describe Dude::Uninstall::GitCheck do
  include RR::DSL

  let(:files) { Object.new }
  let(:sut) { described_class.new(files:) }
  let(:path) { '/h/w/a.json' }
  let(:tracked) { sut.tracked?(path) }
  let(:args) { ['git', '-C', '/h/w', 'ls-files', '--', 'a.json'] }
  let(:ok) { Object.new.tap { stub(_1).success? { true } } }
  let(:failed) { Object.new.tap { stub(_1).success? { false } } }

  context 'with git that tracks the file' do
    before { mock(Open3).capture3(*args) { ["a.json\n", '', ok] } }

    it('says the file is tracked') { expect(tracked).to be true }
  end

  context 'with git that does not track the file in a repo' do
    before { mock(Open3).capture3(*args) { ['', '', ok] } }

    it('says the file is not tracked') { expect(tracked).to be false }
  end

  context 'with no git repo above the file' do
    before do
      %w[/h/w/a.json/.git /h/w/.git /h/.git /.git].each do
        stub(files).exist?(_1) { false }
      end
      mock(Open3).capture3(*args) { ['', 'fatal: not a repo', failed] }
    end

    it('says the file is not tracked') { expect(tracked).to be false }
  end

  context 'with a .git folder above the file' do
    before do
      stub(files).exist?('/h/w/a.json/.git') { false }
      stub(files).exist?('/h/w/.git') { true }
      mock(Open3).capture3(*args) { ['', 'fatal', failed] }
    end

    it('says the file is tracked') { expect(tracked).to be true }
  end

  context 'with a .git file above the file, as a worktree has' do
    before do
      %w[/h/w/a.json/.git /h/w/.git].each do
        stub(files).directory?(_1) { false }
      end
      stub(files).exist?('/h/w/a.json/.git') { false }
      stub(files).exist?('/h/w/.git') { true }
      mock(Open3).capture3(*args) { ['', 'fatal', failed] }
    end

    it('says the file is tracked') { expect(tracked).to be true }
  end

  context 'with a folder missing inside a repo' do
    let(:path) { '/h/w/gone/x.json' }
    let(:gone_args) { ['git', '-C', '/h/w/gone', 'ls-files', '--', 'x.json'] }

    before do
      stub(files).exist?('/h/w/gone/x.json/.git') { false }
      stub(files).exist?('/h/w/gone/.git') { false }
      stub(files).exist?('/h/w/.git') { true }
      mock(Open3).capture3(*gone_args) { ['', 'cannot cd', failed] }
    end

    it('says the file is tracked') { expect(tracked).to be true }
  end

  context 'with a relative path' do
    let(:path) { 'a.json' }
    let(:args) { ['git', '-C', '.', 'ls-files', '--', 'a.json'] }

    before do
      stub(files).exist?("#{File.expand_path(path)}/.git") { false }
      stub(files).exist?("#{File.expand_path('.')}/.git") { true }
      mock(Open3).capture3(*args) { ['', 'fatal', failed] }
    end

    it('checks from the folder it is in') { expect(tracked).to be true }
  end

  context 'with no git on the PATH' do
    before { stub(Open3).capture3(*args) { raise Errno::ENOENT } }

    it('says the file is tracked') { expect(tracked).to be true }
  end

  context 'with the default File' do
    let(:sut) { described_class.new }

    before do
      mock(File).exist?('/h/w/a.json/.git') { false }
      mock(File).exist?('/h/w/.git') { true }
      mock(Open3).capture3(*args) { ['', 'fatal', failed] }
    end

    it('reads the repo from the disk') { expect(tracked).to be true }
  end
end
