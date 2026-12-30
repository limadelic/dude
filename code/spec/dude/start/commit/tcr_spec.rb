require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/start/commit/tcr'

module Dude
  module Start
    module Commit
      describe Tcr do
        let(:files) { %w[file.rb] }
        let(:sut) { described_class.new(files) }
        let(:tests_runner) { Object.new }
        let(:linter) { Object.new }
        let(:commit) { Object.new }
        let(:revert) { Object.new }

        describe '#run' do
          before do
            mock(PlatformDetector).detect(files) { :ruby }
            mock(TestsRunner).new(files, :ruby) { tests_runner }
          end

          context 'when tests and lint pass' do
            before do
              mock(tests_runner).pass? { true }
              mock(Linter).new(files, :ruby) { linter }
              mock(linter).pass? { true }
              mock(GitStageCommit).new(files) { commit }
              mock(commit).execute
              dont_allow(GitRevert).new
            end

            it 'commits and returns true' do
              expect(sut.run).to eq true
            end
          end

          context 'when tests fail' do
            before do
              mock(tests_runner).pass? { false }
              dont_allow(Linter).new
              dont_allow(GitStageCommit).new
              mock(GitRevert).new(files) { revert }
              mock(revert).execute
            end

            it 'reverts and returns false' do
              expect(sut.run).to eq false
            end
          end

          context 'when lint fails' do
            before do
              mock(tests_runner).pass? { true }
              mock(Linter).new(files, :ruby) { linter }
              mock(linter).pass? { false }
              dont_allow(GitStageCommit).new
              mock(GitRevert).new(files) { revert }
              mock(revert).execute
            end

            it 'reverts and returns false' do
              expect(sut.run).to eq false
            end
          end
        end
      end
    end
  end
end
