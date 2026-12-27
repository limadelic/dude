require_relative '../spec_helper'
require_relative "../../lib/dude/commit/git_revert"

describe Dude::Commit::GitRevert, '#execute' do
  include RR::DSL

  let(:shell) { Object.new }

  context 'with single file' do
    let(:sut) { described_class.new(%w[lib/foo.rb], shell: shell) }

    before do
      mock(shell).system('git checkout lib/foo.rb') { true }
    end

    it('restores the file to HEAD') { sut.execute }
  end

  context 'with two files' do
    let(:sut) { described_class.new(%w[lib/foo.rb lib/bar.rb], shell: shell) }

    before do
      mock(shell).system('git checkout lib/foo.rb') { true }
      mock(shell).system('git checkout lib/bar.rb') { true }
    end

    it('restores both files to HEAD') { sut.execute }
  end

  context 'with no shell given' do
    let(:sut) { described_class.new(%w[lib/foo.rb]) }

    before do
      mock(Kernel).system('git checkout lib/foo.rb') { true }
    end

    it('restores via Kernel by default') { sut.execute }
  end
end
