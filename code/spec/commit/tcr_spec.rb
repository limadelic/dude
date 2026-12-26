require_relative '../spec_helper'
require_relative "../../lib/dude/commit/tcr"

describe Dude::Commit::Tcr do
  include RR::DSL

  let(:files) { %w[file.rb] }
  let(:sut) { described_class.new(files) }
  let(:tests_runner) { Object.new }
  let(:linter) { Object.new }
  let(:commit) { Object.new }
  let(:revert) { Object.new }

  before do
    stub(Dude::Commit::PlatformDetector).detect(files) { :ruby }
    stub(Dude::Commit::TestsRunner).new(files, :ruby) { tests_runner }
    stub(Dude::Commit::Linter).new(files, :ruby) { linter }
    stub(Dude::Commit::GitStageCommit).new(files) { commit }
    stub(Dude::Commit::GitRevert).new(files) { revert }
    stub(tests_runner).pass? { true }
    stub(linter).pass? { true }
    stub(commit).execute
    stub(revert).execute
  end

  describe '#run' do
    it 'returns true when tests and lint pass' do
      expect(sut.run).to eq true
    end

    it 'returns false when tests fail' do
      stub(tests_runner).pass? { false }

      expect(sut.run).to eq false
    end

    it 'returns false when lint fails' do
      stub(linter).pass? { false }

      expect(sut.run).to eq false
    end
  end
end
