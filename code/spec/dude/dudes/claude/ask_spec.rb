require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/claude'

describe Dude::Dudes::Claude::Ask do
  include RR::DSL

  let(:sut) { described_class.new(arguments, folder, refusal, shell) }
  let(:shell) { Object.new }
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
    stub(shell).run(unset, 'claude', *arguments, chdir: folder) { answer }
  end

  describe '#call' do
    it 'gives the job that is new after the human says yes' do
      expect(sut.call).to eq 'backgrounded · new1'
    end

    context 'with no shell given' do
      let(:sut) { described_class.new(arguments, folder, refusal) }
      let(:shell) { Dude::Shell }

      it('asks on the shell') { expect(sut.call).to end_with('new1') }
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
    let(:input) { Object.new }
    let(:output) { Object.new }
    let(:typed) { true }
    let(:shown) { true }
    let(:terminal) { described_class.terminal?(input, output) }

    before do
      stub(input).tty? { typed }
      stub(output).tty? { shown }
    end

    it('is true with two terminals') { expect(terminal).to be(true) }

    context 'when stdout is a pipe' do
      let(:shown) { false }

      it('is false') { expect(terminal).to be(false) }
    end

    context 'when stdin is a pipe' do
      let(:typed) { false }

      it('is false') { expect(terminal).to be(false) }
    end

    context 'with no streams given' do
      let(:input) { $stdin }
      let(:output) { $stdout }
      let(:terminal) { described_class.terminal? }

      it('looks at stdin and stdout') { expect(terminal).to be(true) }

      context 'when only stdout is a terminal' do
        let(:typed) { false }

        it('is false') { expect(terminal).to be(false) }
      end

      context 'when only stdin is a terminal' do
        let(:shown) { false }

        it('is false') { expect(terminal).to be(false) }
      end
    end
  end
end
