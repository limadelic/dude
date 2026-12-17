require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'

describe Dude::Helpers::LocalCommand do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:line) { Object.new }
  let(:guard) { Object.new }
  let(:local) { 'Your local: /fixture/silo/CLAUDE.local.md.' }

  before do
    stub(STDIN).read { '{"session_id":"sid","cwd":"/fixture/silo"}' }
    stub(Dir).home { '/fixture' }
    stub(Dude::Local::Line).new(anything, '/fixture/.claude') { line }
    stub(line).call { local }
    stub(Dude::Local::Guard).new(anything, '/fixture/.claude') { guard }
  end

  describe '#line' do
    it 'prints the line for this session' do
      expect { sut.line }.to output("#{local}\n").to_stdout
    end
  end

  describe '#guard' do
    it 'allows the tool call when there is no refusal' do
      stub(guard).refusal { nil }

      expect { sut.guard }.not_to output.to_stderr
    end

    context 'when there is a refusal' do
      before do
        stub(guard).refusal { 'Blocked: nope' }
        stub(sut).warn(anything)
      end

      it 'exits with status 2' do
        expect { sut.guard }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(2)
        end
      end

      it 'warns the refusal' do
        stub(sut).warn('Blocked: nope')

        expect { sut.guard }.to raise_error(SystemExit)
      end
    end
  end
end
