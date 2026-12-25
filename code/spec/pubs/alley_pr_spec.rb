require_relative '../spec_helper'
require_relative "../../lib/dude/pubs/alley_pr"
require_relative "../../lib/dude/helpers/wait"

describe Dude::Pubs::AlleyPr do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:wait) { Object.new }

  before do
    stub(Dude::Helpers::Wait).new { wait }
    stub(wait).until { |&block| block.call }
  end

  describe '#configured_workflow_org' do
    it 'reads the org from the env' do
      saved = ENV['ALLEY_PR_WORKFLOW_ORG']
      ENV['ALLEY_PR_WORKFLOW_ORG'] = 'BuildBot'
      expect(sut.send(:configured_workflow_org)).to eq 'BuildBot'
    ensure
      ENV['ALLEY_PR_WORKFLOW_ORG'] = saved
    end
  end

  describe '#execute' do
    context 'on main branch' do
      it 'raises error' do
        stub(sut).`('git branch --show-current') { 'main' }
        expect { sut.execute }.to raise_error('Cannot run on main branch')
      end
    end

    before do
      stub(sut).`('git branch --show-current') { 'feature-branch' }
      stub(sut).`(/git push/) { '' }
      stub(sut).`(/gh workflow run/) { '' }
      stub(sut).`(/gh run list.*databaseId/) { '12345' }
      stub(sut).`(/gh run list.*status/) { 'completed' }
      stub(sut).`(/git remote get-url/) { 'git@github.com:BuildBot/dude.git' }
      stub(sut).`(/gh run view.*conclusion/) { 'success' }
      stub(sut).`(/gh pr list.*head/) { 'https://github.com/BuildBot/dude/pull/123' }
      stub(sut).`(/pbcopy/) { '' }
      stub(sut).`(/git commit/) { '' }
      stub(sut).configured_workflow_org { 'BuildBot' }
    end

    context 'happy path' do
      it 'executes full sequence and returns PR URL' do
        expect(sut.execute).to eq 'https://github.com/BuildBot/dude/pull/123'
      end
    end

    context 'workflow fails' do
      before do
        stub(sut).`(/gh run view.*conclusion/) { 'failure' }
      end

      it 'raises error with run URL' do
        expect { sut.execute }.to raise_error(
          'Workflow failed: https://github.com/BuildBot/dude/actions/runs/12345'
        )
      end
    end

    context 'no PR found' do
      before do
        stub(sut).`(/gh pr list.*head/) { '' }
      end

      it 'raises error with run URL' do
        expect { sut.execute }.to raise_error(
          'No PR found: https://github.com/BuildBot/dude/actions/runs/12345'
        )
      end
    end

    context 'multiple PRs found' do
      before do
        stub(sut).`(/gh pr list.*head/) {
          "https://github.com/BuildBot/dude/pull/122\nhttps://github.com/BuildBot/dude/pull/123"
        }
      end

      it 'uses newest PR and warns' do
        mock($stdout).puts(/Multiple PRs found, using newest/)
        expect(sut.execute).to eq 'https://github.com/BuildBot/dude/pull/123'
      end

      it 'copies the newest PR and pushes the skip ci commit' do
        mock(sut).`(%r{pull/123" \| pbcopy}) { '' }
        mock(sut).`(/git commit --allow-empty/) { '' }
        expect { sut.execute }.to output(/Multiple PRs/).to_stdout
      end
    end

    context 'workflow not configured' do
      before do
        stub(sut).configured_workflow_org { nil }
        stub(sut).`(/git remote get-url/) { 'git@github.com:foo/bar.git' }
        stub(sut).`(/gh pr create --fill/) { 'https://github.com/foo/bar/pull/1' }
      end

      it 'creates PR via gh cli' do
        expect(sut.execute).to eq 'https://github.com/foo/bar/pull/1'
      end

      it 'pushes the branch and copies the PR to the clipboard' do
        mock(sut).`('git push -u origin feature-branch 2>&1') { '' }
        mock(sut).`(%r{pull/1" \| pbcopy}) { '' }
        sut.execute
      end
    end
  end
end
