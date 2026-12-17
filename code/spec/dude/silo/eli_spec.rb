require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/eli'

describe Dude::Silo::Eli do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/fixture/nag/CLAUDE.local.md' }
  let(:status) { Object.new }
  let(:out) { '' }
  let(:err) { '' }
  let(:exit_code) { 0 }
  let(:run) { [out, err, status] }

  before do
    stub(status).exitstatus { exit_code }
    stub(Open3).capture3('eli', '--profile', 'local', path) { run }
  end

  describe '#call' do
    it 'is ok when eli exits 0' do
      expect(sut.call).to eq('ok eli')
    end

    context 'when eli exits 0 with text on stderr' do
      let(:err) { "warn\n" }

      it 'is ok' do
        expect(sut.call).to eq('ok eli')
      end
    end

    context 'when eli exits 1 with hits' do
      let(:exit_code) { 1 }
      let(:out) { "#{path}:3 rule-x bad line\n" }

      it 'shows the lines of eli as they are' do
        expect(sut.call).to eq(out)
      end
    end

    context 'when eli exits 2' do
      let(:exit_code) { 2 }
      let(:err) { "bad flag\n" }

      it 'is bad with the exit code and the reason' do
        expect(sut.call).to eq('bad eli: exit 2: bad flag')
      end
    end

    context 'when eli is killed by a signal' do
      let(:exit_code) { nil }
      let(:err) { "killed\n" }

      it 'is bad with the reason' do
        expect(sut.call).to start_with('bad eli: ')
      end
    end

    context 'when eli is not installed' do
      let(:run) { raise Errno::ENOENT, 'eli' }

      it 'is bad as not found' do
        expect(sut.call).to eq('bad eli: not found')
      end
    end
  end

  describe '.rules' do
    let(:rules) { "- dude local: words\n" }
    let(:rules_run) { [rules, err, status] }

    before do
      stub(Open3).capture3('eli', '--rules', 'local') { rules_run }
    end

    it 'prints the rules of eli as they are' do
      expect(described_class.rules).to eq(rules)
    end

    context 'when eli exits 2' do
      let(:exit_code) { 2 }
      let(:err) { "bad flag\n" }

      it 'is bad with the exit code and the reason' do
        expect(described_class.rules).to eq('bad eli: exit 2: bad flag')
      end
    end

    context 'when eli is killed by a signal' do
      let(:exit_code) { nil }
      let(:err) { "killed\n" }

      it 'is bad with the reason' do
        expect(described_class.rules).to start_with('bad eli: ')
      end
    end

    context 'when eli is not installed' do
      let(:rules_run) { raise Errno::ENOENT, 'eli' }

      it 'is bad as not found' do
        expect(described_class.rules).to eq('bad eli: not found')
      end
    end
  end
end
