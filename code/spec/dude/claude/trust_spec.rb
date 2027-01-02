require_relative '../../spec_helper'
require_relative '../../../lib/dude/claude/cli'

module Dude
  module Claude
    describe Trust do
      let(:sut) { described_class.new(unset, arguments, folder, refusal) }
      let(:unset) do
        { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }
      end
      let(:arguments) { ['--bg', '--name', 'robin'] }
      let(:folder) { '/fixture/dom/fig' }
      let(:refusal) { 'Workspace not trusted. Run `claude` once.' }
      let(:agents) { Object.new }
      let(:before_rows) { [{ 'id' => 'old1' }] }
      let(:after_rows) do
        [{ 'id' => 'old1' }, { 'id' => 'new1', 'name' => 'robin' }]
      end
      let(:listings) { [before_rows, after_rows] }
      let(:answer) { true }

      before do
        stub(Agents).new { agents }
        stub(agents).rows('--all') { listings.shift }
        stub(Shell)
          .run(unset, 'claude', *arguments, chdir: folder) do
          answer
        end
      end

      describe '#call' do
        it 'gives the job that is new after the human says yes' do
          expect(sut.call).to eq 'backgrounded · new1'
        end

        context 'when the human says no' do
          let(:answer) { false }
          let(:failing) { raise_error(Failure::Failed, refusal) }

          it('raises the refusal of claude') { expect { sut.call }.to failing }
        end

        context 'when another session is new with a different name' do
          let(:after_rows) do
            [
              { 'id' => 'old1' }, { 'id' => 'other', 'name' => 'walter' },
              { 'id' => 'new1', 'name' => 'robin' }
            ]
          end

          it 'gives the job of the name after --name' do
            expect(sut.call).to eq 'backgrounded · new1'
          end
        end

        context 'when the launch has no --name' do
          let(:arguments) { ['--bg'] }
          let(:after_rows) do
            [{ 'id' => 'old1' }, { 'id' => 'other', 'name' => 'walter' }]
          end

          it 'gives no job id and does not fail' do
            expect(sut.call).to eq 'backgrounded · '
          end
        end

        context 'when no job is new' do
          let(:listings) { [[{ 'id' => 'old1' }], [{ 'id' => 'old1' }]] }

          it 'gives no job id' do
            expect(sut.call).to eq 'backgrounded · '
          end
        end
      end

      describe '.terminal?' do
        let(:input) { Object.new }
        let(:output) { Object.new }
        let(:typed) { true }
        let(:shown) { true }
        let(:tty) { described_class.terminal? }

        before do
          stub(Terminal).input { input }
          stub(Terminal).output { output }
          stub(input).tty? { typed }
          stub(output).tty? { shown }
        end

        it('is true with two terminals') { expect(tty).to be(true) }

        context 'when stdout is a pipe' do
          let(:shown) { false }

          it('is false') { expect(tty).to be(false) }
        end

        context 'when stdin is a pipe' do
          let(:typed) { false }

          it('is false') { expect(tty).to be(false) }
        end
      end
    end
  end
end
