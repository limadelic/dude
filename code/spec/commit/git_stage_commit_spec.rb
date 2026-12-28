require_relative '../spec_helper'
require_relative "../../lib/dude/commit/git_stage_commit"

describe Dude::Commit::GitStageCommit, '#execute' do
  include RR::DSL

  let(:shell) { Object.new }
  let(:failed) { 'failed: cannot commit foo.rb' }
  let(:run) { sut.execute }

  before do
    @stderr = $stderr
    $stderr = StringIO.new
  end

  after { $stderr = @stderr }

  context 'with single file' do
    let(:sut) { described_class.new(%w[lib/foo.rb], shell: shell) }

    before do
      mock(shell).system('git', 'add', '--', 'lib/foo.rb') { true }.ordered
      mock(shell).system(
        'git', 'commit', '-m', 'TCR: foo.rb', '--', 'lib/foo.rb'
      ) { true }.ordered
    end

    it('stages the file and commits it under its name') { sut.execute }
  end

  context 'with two files' do
    let(:sut) { described_class.new(%w[lib/foo.rb lib/bar.rb], shell: shell) }

    before do
      mock(shell).system(
        'git', 'add', '--', 'lib/foo.rb', 'lib/bar.rb'
      ) { true }.ordered
      mock(shell).system(
        'git', 'commit', '-m', 'TCR: foo.rb, bar.rb', '--',
        'lib/foo.rb', 'lib/bar.rb'
      ) { true }.ordered
    end

    it('stages both files then commits them in the order given') { sut.execute }
  end

  context 'when git add fails' do
    let(:sut) { described_class.new(%w[lib/foo.rb], shell: shell) }

    before do
      mock(shell).system('git', 'add', '--', 'lib/foo.rb') { false }
      dont_allow(shell).system(
        'git', 'commit', '-m', 'TCR: foo.rb', '--', 'lib/foo.rb'
      )
    end

    it('aborts on add') { expect { run }.to raise_error(SystemExit, failed) }
  end

  context 'when git commit fails' do
    let(:sut) { described_class.new(%w[lib/foo.rb], shell: shell) }

    before do
      mock(shell).system('git', 'add', '--', 'lib/foo.rb') { true }.ordered
      mock(shell).system(
        'git', 'commit', '-m', 'TCR: foo.rb', '--', 'lib/foo.rb'
      ) { false }.ordered
    end

    it('aborts on commit') { expect { run }.to raise_error(SystemExit, failed) }
  end

  context 'with no shell given' do
    let(:sut) { described_class.new(%w[lib/foo.rb]) }

    before do
      mock(Kernel).system('git', 'add', '--', 'lib/foo.rb') { true }.ordered
      mock(Kernel).system(
        'git', 'commit', '-m', 'TCR: foo.rb', '--', 'lib/foo.rb'
      ) { true }.ordered
    end

    it('stages and commits via Kernel by default') { sut.execute }
  end
end
