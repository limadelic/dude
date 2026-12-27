require_relative '../../spec_helper'
require 'dude/uninstall/git_check'
require 'tmpdir'
require 'fileutils'

describe Dude::Uninstall::GitCheck do
  include RR::DSL

  around do |example|
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      example.run
    end
  end

  let(:sut) { described_class.new }
  let(:file) { File.join(@dir, 'a.json') }
  let(:args) { ['git', '-C', @dir, 'ls-files', '--', 'a.json'] }
  let(:ok) { double(success?: true) }
  let(:failed) { double(success?: false) }
  let(:gone) { File.join(@dir, 'gone') }

  it 'says a file with no git repo above it is not tracked' do
    mock(Open3).capture3(*args) { ['', 'fatal: not a git repository', failed] }
    expect(sut.tracked?(file)).to be false
  end

  it 'says a file that git tracks is tracked' do
    mock(Open3).capture3(*args) { ["a.json\n", '', ok] }
    expect(sut.tracked?(file)).to be true
  end

  it 'says a file that git does not track in a repo is not tracked' do
    mock(Open3).capture3(*args) { ['', '', ok] }
    expect(sut.tracked?(file)).to be false
  end

  it 'says tracked when a folder is missing inside a repo' do
    FileUtils.mkdir(File.join(@dir, '.git'))
    mock(Open3).capture3('git', '-C', gone, 'ls-files', '--', 'x.json') { ['', 'cannot change directory', failed] }
    expect(sut.tracked?(File.join(gone, 'x.json'))).to be true
  end

  it 'says tracked when git is not on PATH' do
    allow(Open3).to receive(:capture3).and_raise(Errno::ENOENT)
    expect(sut.tracked?(file)).to be true
  end
end
