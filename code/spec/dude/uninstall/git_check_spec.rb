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

  def stand(entry, folder: false, file: false)
    stub(files).exist?(entry) { folder || file }
    stub(files).directory?(entry) { folder }
    stub(files).file?(entry) { file }
  end

  def ascent(dir)
    dir == File.dirname(dir) ? [dir] : [dir, *ascent(File.dirname(dir))]
  end

  def stand_up(from, repo = nil, **kind)
    ascent(from).each do |dir|
      entry = File.join(dir, '.git')
      stand(entry, **(entry == repo ? kind : {}))
    end
  end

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
      stand_up('/h/w/a.json')
      mock(Open3).capture3(*args) { ['', 'fatal: not a repo', failed] }
    end

    it('says the file is not tracked') { expect(tracked).to be false }
  end

  context 'with a .git folder above the file' do
    before do
      stand_up('/h/w/a.json', '/h/w/.git', folder: true)
      mock(Open3).capture3(*args) { ['', 'fatal', failed] }
    end

    it('says the file is tracked') { expect(tracked).to be true }
  end

  context 'with a .git file above the file, as a worktree has' do
    before do
      stand_up('/h/w/a.json', '/h/w/.git', file: true)
      mock(Open3).capture3(*args) { ['', 'fatal', failed] }
    end

    it('says the file is tracked') { expect(tracked).to be true }
  end

  context 'with a folder missing inside a repo' do
    let(:path) { '/h/w/gone/x.json' }
    let(:gone_args) { ['git', '-C', '/h/w/gone', 'ls-files', '--', 'x.json'] }

    before do
      stand_up('/h/w/gone/x.json', '/h/w/.git', folder: true)
      mock(Open3).capture3(*gone_args) { ['', 'cannot cd', failed] }
    end

    it('says the file is tracked') { expect(tracked).to be true }
  end

  context 'with a relative path' do
    let(:path) { 'a.json' }
    let(:args) { ['git', '-C', '.', 'ls-files', '--', 'a.json'] }
    let(:here) { File.expand_path('.') }

    before do
      stand_up(File.expand_path(path), "#{here}/.git", folder: true)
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
