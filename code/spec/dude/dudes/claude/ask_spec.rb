require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/claude'

describe Dude::Dudes::Claude::Ask do
  include RR::DSL

  let(:sut) { described_class.new(arguments, folder, refusal) }
  let(:arguments) { ['--bg', '--name', 'robin'] }
  let(:folder) { '/fixture/dom/fig' }
  let(:refusal) { 'Workspace not trusted. Run `claude` once.' }
  let(:unset) { described_class::UNSET }
  let(:agents) { Object.new }
  let(:before_rows) { [{ 'id' => 'old1' }] }
  let(:after_rows) do
    [{ 'id' => 'old1' }, { 'id' => 'new1', 'name' => 'robin' }]
  end
  let(:listings) { [before_rows, after_rows] }
  let(:answer) { true }

  before do
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { listings.shift }
    stub(sut).system(unset, 'claude', *arguments, chdir: folder) { answer }
  end

  describe '#call' do
    it 'gives the job that is new after the human says yes' do
      expect(sut.call).to eq 'backgrounded · new1'
    end

    context 'when the human says no' do
      let(:answer) { false }

      it 'raises the refusal of claude' do
        expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed, refusal)
      end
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
    it 'is true when stdin and stdout are terminals' do
      stub($stdin).tty? { true }
      stub($stdout).tty? { true }
      expect(described_class.terminal?).to be true
    end

    it 'is false when stdout is a pipe' do
      stub($stdin).tty? { true }
      stub($stdout).tty? { false }
      expect(described_class.terminal?).to be false
    end
  end
end
