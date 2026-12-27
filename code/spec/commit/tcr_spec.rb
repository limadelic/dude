require_relative '../spec_helper'
require_relative '../../lib/dude/commit/tcr'

describe Dude::Commit::Tcr do
  include RR::DSL

  let(:files) { %w[file.rb] }
  let(:sut) { described_class.new(files) }
  let(:tests_runner) { Object.new }
  let(:linter) { Object.new }
  let(:commit) { Object.new }
  let(:revert) { Object.new }

  describe '#run' do
    before do
      mock(Dude::Commit::PlatformDetector).detect(files) { :ruby }
      mock(Dude::Commit::TestsRunner).new(files, :ruby) { tests_runner }
    end

    context 'when tests and lint pass' do
      before do
        mock(tests_runner).pass? { true }
        mock(Dude::Commit::Linter).new(files, :ruby) { linter }
        mock(linter).pass? { true }
        mock(Dude::Commit::GitStageCommit).new(files) { commit }
        mock(commit).execute
        dont_allow(Dude::Commit::GitRevert).new
      end

      it 'commits and returns true' do
        expect(sut.run).to eq true
      end
    end

    context 'when tests fail' do
      before do
        mock(tests_runner).pass? { false }
        dont_allow(Dude::Commit::Linter).new
        dont_allow(Dude::Commit::GitStageCommit).new
        mock(Dude::Commit::GitRevert).new(files) { revert }
        mock(revert).execute
      end

      it 'reverts and returns false' do
        expect(sut.run).to eq false
      end
    end

    context 'when lint fails' do
      before do
        mock(tests_runner).pass? { true }
        mock(Dude::Commit::Linter).new(files, :ruby) { linter }
        mock(linter).pass? { false }
        dont_allow(Dude::Commit::GitStageCommit).new
        mock(Dude::Commit::GitRevert).new(files) { revert }
        mock(revert).execute
      end

      it 'reverts and returns false' do
        expect(sut.run).to eq false
      end
    end
  end
end
