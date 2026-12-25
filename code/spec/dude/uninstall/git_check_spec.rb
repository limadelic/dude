require_relative '../../spec_helper'
require 'dude/uninstall/git_check'
require 'tmpdir'

describe Dude::Uninstall::GitCheck do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      example.run
    end
  end

  let(:sut) { described_class.new }
  let(:file) { File.join(@dir, 'a.json') }

  def repo = system('git', '-C', @dir, 'init', '-q')

  it 'says a file with no git repo above it is not tracked' do
    File.write(file, '{}')
    expect(sut.tracked?(file)).to be false
  end

  it 'says a file that git tracks is tracked' do
    File.write(file, '{}')
    repo
    system('git', '-C', @dir, 'add', 'a.json')
    expect(sut.tracked?(file)).to be true
  end

  it 'says a file that git does not track in a repo is not tracked' do
    File.write(file, '{}')
    repo
    expect(sut.tracked?(file)).to be false
  end

  it 'says tracked when a folder is missing inside a repo' do
    repo
    expect(sut.tracked?(File.join(@dir, 'gone', 'x.json'))).to be true
  end

  it 'says tracked when git is not on PATH' do
    allow(Open3).to receive(:capture3).and_raise(Errno::ENOENT)
    expect(sut.tracked?(file)).to be true
  end
end
