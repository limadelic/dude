require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/claude'

describe Dude::Dudes::Claude::Start do
  include RR::DSL

  let(:call) { Object.new }
  let(:ask) { Object.new }
  let(:question) { Object.new }
  let(:folder) { '/fixture/dom/fig' }
  let(:arguments) { ['--bg', '--name', 'robin'] }
  let(:refusal) { 'Workspace not trusted. Run `claude` once.' }
  let(:message) { refusal }
  let(:failed) { Dude::Dudes::Claude::Failed }
  let(:failure) { failed.new(message, all: "starting\n#{refusal}\n") }
  let(:terminal) { true }
  let(:sut) { described_class.new(call, ask) }
  let(:result) { sut.run(*arguments, chdir: folder) }

  before do
    stub(call).run(*arguments, chdir: folder) { raise failure }
    stub(ask).terminal? { terminal }
    stub(ask).new(arguments, folder, message) { question }
    stub(question).call { 'backgrounded · 2b3c4d5e' }
  end

  context 'when claude runs' do
    let(:out) { "backgrounded · 1a2b3c4d · robin\n" }

    before { stub(call).run(*arguments, chdir: folder) { out } }

    it('returns the output') { expect(result).to eq out }

    context 'when the output quotes the refusal' do
      let(:out) { "#{refusal}\n" }

      before { dont_allow(ask).new }

      it('asks nothing') { expect(result).to eq out }
    end
  end

  context 'when claude refuses the folder' do
    it 'asks on the terminal and returns the job it made' do
      expect(result).to eq 'backgrounded · 2b3c4d5e'
    end

    context 'when the message is a warning' do
      let(:message) { 'warning: slow start' }

      it 'asks on the terminal' do
        expect(result).to eq 'backgrounded · 2b3c4d5e'
      end
    end

    context 'when there is no terminal' do
      let(:terminal) { false }

      it 'raises the refusal' do
        expect { result }.to raise_error(failed, refusal)
      end
    end
  end

  context 'when claude fails for another reason on a terminal' do
    let(:failure) { failed.new('no room') }

    before { dont_allow(ask).new }

    it 'raises it without asking' do
      expect { result }.to raise_error(failed, 'no room')
    end
  end
end
