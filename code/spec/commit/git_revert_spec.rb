require_relative '../spec_helper'
require_relative "../../lib/dude/commit/git_revert"

describe Dude::Commit::GitRevert, '#execute' do
  include RR::DSL

  let(:shell) { Object.new }

  context 'with single file' do
    let(:sut) { described_class.new(%w[lib/foo.rb], shell: shell) }

    before do
      mock(shell).system('git', 'checkout', '--', 'lib/foo.rb') { true }
    end

    it('restores the file to HEAD') { sut.execute }
  end

  context 'with two files' do
    let(:sut) { described_class.new(%w[lib/foo.rb lib/bar.rb], shell: shell) }

    before do
      mock(shell).system('git', 'checkout', '--', 'lib/foo.rb') { true }
      mock(shell).system('git', 'checkout', '--', 'lib/bar.rb') { true }
    end

    it('restores both files to HEAD') { sut.execute }
  end

  context 'with a file named latest.rb' do
    let(:sut) { described_class.new(%w[lib/latest.rb], shell: shell) }

    before do
      mock(shell).system('git', 'checkout', '--', 'lib/latest.rb') { true }
    end

    it('restores latest.rb, since it is no test') { sut.execute }
  end

  context 'with a spec helper named walter_spec_helper.rb' do
    let(:file) { 'walter_spec_helper.rb' }
    let(:sut) { described_class.new([file], shell: shell) }

    before do
      mock(shell).system('git', 'checkout', '--', file) { true }
    end

    it('restores walter_spec_helper.rb, since it is no test') { sut.execute }
  end

  context 'with a test file among source files' do
    let(:sut) do
      described_class.new(%w[lib/foo.rb spec/foo_spec.rb], shell: shell)
    end

    before do
      mock(shell).system('git', 'checkout', '--', 'lib/foo.rb') { true }
    end

    it('leaves the test file out of the revert') { sut.execute }
  end

  context 'with only test files' do
    let(:sut) do
      described_class.new(%w[spec/foo_spec.rb test/bar_test.rb], shell: shell)
    end

    before do
      dont_allow(shell).system.with_any_args
    end

    it('does not call git when only tests are given') { sut.execute }
  end

  context 'with a _spec file' do
    let(:sut) { described_class.new(%w[spec/foo_spec.rb], shell: shell) }

    before do
      dont_allow(shell).system.with_any_args
    end

    it('leaves foo_spec.rb on red') { sut.execute }
  end

  context 'with a _test file' do
    let(:sut) { described_class.new(%w[test/foo_test.rb], shell: shell) }

    before do
      dont_allow(shell).system.with_any_args
    end

    it('leaves foo_test.rb on red') { sut.execute }
  end

  context 'with a .spec file' do
    let(:sut) { described_class.new(%w[spec/foo.spec.rb], shell: shell) }

    before do
      dont_allow(shell).system.with_any_args
    end

    it('leaves foo.spec.rb on red') { sut.execute }
  end

  context 'with a .test file' do
    let(:sut) { described_class.new(%w[test/foo.test.rb], shell: shell) }

    before do
      dont_allow(shell).system.with_any_args
    end

    it('leaves foo.test.rb on red') { sut.execute }
  end

  context 'with a Test file' do
    let(:sut) { described_class.new(%w[test/FooTest.rb], shell: shell) }

    before do
      dont_allow(shell).system.with_any_args
    end

    it('leaves FooTest.rb on red') { sut.execute }
  end

  context 'with a Tests file' do
    let(:sut) { described_class.new(%w[test/FooTests.rb], shell: shell) }

    before do
      dont_allow(shell).system.with_any_args
    end

    it('leaves FooTests.rb on red') { sut.execute }
  end

  context 'with no shell given' do
    let(:sut) { described_class.new(%w[lib/foo.rb]) }

    before do
      mock(Kernel).system('git', 'checkout', '--', 'lib/foo.rb') { true }
    end

    it('restores via Kernel by default') { sut.execute }
  end
end
