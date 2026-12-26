require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/claude'

describe Dude::Dudes::Claude do
  include RR::DSL

  let(:sut) { described_class }
  let(:folder) { '/fixture/dom/fig' }
  let(:arguments) { ['--bg', '--name', 'robin'] }
  let(:unset) { described_class::UNSET }
  let(:refusal) { 'Workspace not trusted. Run `claude` once.' }
  let(:status) { Object.new }
  let(:ok) { true }
  let(:out) { "backgrounded · 1a2b3c4d · robin\n" }
  let(:err) { '' }
  let(:terminal) { true }
  let(:ask) { Object.new }

  before do
    stub(Dir).exist? { true }
    stub(status).success? { ok }
    stub(Dude::Launch::Child).capture3(
      unset, 'claude', *arguments, chdir: folder
    ) do
      [out, err, status]
    end
    stub(Dude::Dudes::Claude::Ask).terminal? { terminal }
  end

  describe '.start' do
    it 'returns the output when claude runs' do
      expect(sut.start(*arguments, chdir: folder)).to eq out
    end

    context 'when claude refuses the folder' do
      let(:ok) { false }
      let(:err) { "starting\n#{refusal}\n" }

      context 'on a terminal' do
        before do
          stub(Dude::Dudes::Claude::Ask).new(arguments, folder, refusal) { ask }
          stub(ask).call { 'backgrounded · 2b3c4d5e' }
        end

        it 'asks on the terminal and returns the job it made' do
          job = sut.start(*arguments, chdir: folder)
          expect(job).to eq 'backgrounded · 2b3c4d5e'
        end
      end

      context 'with no terminal' do
        let(:terminal) { false }

        it 'raises the refusal' do
          expect { sut.start(*arguments, chdir: folder) }
            .to raise_error(sut::Failed, refusal)
        end
      end
    end

    context 'when the refusal is on stdout and a warning on stderr' do
      let(:ok) { false }
      let(:out) { "#{refusal}\n" }
      let(:err) { "warning: slow start\n" }

      it 'asks on the terminal' do
        stub(Dude::Dudes::Claude::Ask)
          .new(arguments, folder, 'warning: slow start') { ask }
        stub(ask).call { 'backgrounded · 2b3c4d5e' }
        job = sut.start(*arguments, chdir: folder)
        expect(job).to eq 'backgrounded · 2b3c4d5e'
      end
    end

    context 'when a success quotes the refusal' do
      let(:out) { "#{refusal}\n" }

      it 'returns the output and asks nothing' do
        dont_allow(Dude::Dudes::Claude::Ask).new
        expect(sut.start(*arguments, chdir: folder)).to eq out
      end
    end

    context 'when claude fails for another reason on a terminal' do
      let(:ok) { false }
      let(:err) { "no room\n" }

      it 'raises it without asking' do
        dont_allow(Dude::Dudes::Claude::Ask).new
        expect { sut.start(*arguments, chdir: folder) }
          .to raise_error(sut::Failed, 'no room')
      end
    end
  end
end
