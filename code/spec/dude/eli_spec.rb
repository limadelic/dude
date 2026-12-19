require_relative '../spec_helper'
require_relative '../../lib/dude/eli'

describe Dude::Eli do
  include RR::DSL

  let(:profile) { 'local' }
  let(:file) { '/fixture/nag/CLAUDE.local.md' }
  let(:status) { Object.new }
  let(:out) { '' }
  let(:err) { '' }
  let(:exit_code) { 0 }
  let(:result) { [out, err, status] }

  before do
    stub(status).exitstatus { exit_code }
  end

  describe '.rules' do
    let(:out) { "- dude local: words\n- nag: words\n" }

    before do
      stub(Open3).capture3('eli', '--rules', profile) { result }
    end

    it 'returns the rules as lines' do
      expect(described_class.rules(profile))
        .to eq(['- dude local: words', '- nag: words'])
    end

    context 'when eli exits 1 with no output' do
      let(:exit_code) { 1 }
      let(:out) { '' }

      it 'returns no lines' do
        expect(described_class.rules(profile)).to eq([])
      end
    end

    context 'when eli exits 2' do
      let(:exit_code) { 2 }
      let(:err) { "bad flag\n" }

      it 'returns one line with the reason' do
        expect(described_class.rules(profile)).to eq(['eli: bad flag'])
      end
    end

    context 'when eli is not installed' do
      let(:result) { raise Errno::ENOENT, 'eli' }

      it 'returns one line as not found' do
        expect(described_class.rules(profile)).to eq(['eli: not found'])
      end
    end

    context 'when eli is killed by a signal' do
      let(:exit_code) { nil }

      before do
        stub(status).to_s { 'pid 123 SIGKILL (signal 9)' }
      end

      it 'returns one line with the status as reason' do
        expect(described_class.rules(profile))
          .to eq(['eli: pid 123 SIGKILL (signal 9)'])
      end
    end

    context 'when eli exits 1 with lines' do
      let(:exit_code) { 1 }
      let(:out) { "- dude local: words\n" }

      it 'returns the lines' do
        expect(described_class.rules(profile)).to eq(['- dude local: words'])
      end
    end
  end

  describe '.check' do
    before do
      stub(Open3).capture3('eli', '--profile', profile, file) { result }
    end

    it 'returns no lines when eli exits 0' do
      expect(described_class.check(profile, file)).to eq([])
    end

    context 'when eli exits 0 and says the file is clean' do
      let(:out) { "#{file} is clean\n" }

      it 'returns no lines' do
        expect(described_class.check(profile, file)).to eq([])
      end
    end

    context 'when eli exits 1 with hits' do
      let(:exit_code) { 1 }
      let(:out) { "#{file}:3 plum/pit too ripe\n#{file}:9 fig/jam too sweet\n" }

      it 'returns the hits as lines' do
        expect(described_class.check(profile, file)).to eq(
          ["#{file}:3 plum/pit too ripe", "#{file}:9 fig/jam too sweet"]
        )
      end
    end

    context 'when eli exits 2 with output' do
      let(:exit_code) { 2 }
      let(:out) { "#{file}:3 plum/pit too ripe\n" }
      let(:err) { "bad flag\n" }

      it 'returns one line with the reason' do
        expect(described_class.check(profile, file)).to eq(['eli: bad flag'])
      end
    end

    context 'when eli exits 1 with no output and a reason on stderr' do
      let(:exit_code) { 1 }
      let(:err) { "bad plum file\n" }

      it 'returns one line with the reason' do
        expect(described_class.check(profile, file))
          .to eq(['eli: bad plum file'])
      end
    end

    context 'when eli exits 1 with no output and no reason' do
      let(:exit_code) { 1 }

      before do
        stub(status).to_s { 'pid 123 exit 1' }
      end

      it 'returns one line with the status as reason' do
        expect(described_class.check(profile, file))
          .to eq(['eli: pid 123 exit 1'])
      end
    end

    context 'when eli is not installed' do
      let(:result) { raise Errno::ENOENT, 'eli' }

      it 'returns one line as not found' do
        expect(described_class.check(profile, file)).to eq(['eli: not found'])
      end
    end

    context 'when eli is not executable' do
      let(:result) { raise Errno::EACCES, 'eli' }

      it 'returns one line with the system reason' do
        expect(described_class.check(profile, file))
          .to eq(['eli: Permission denied - eli'])
      end
    end

    context 'when eli is killed by a signal' do
      let(:exit_code) { nil }

      before do
        stub(status).to_s { 'pid 123 SIGKILL (signal 9)' }
      end

      it 'returns one line with the status as reason' do
        expect(described_class.check(profile, file))
          .to eq(['eli: pid 123 SIGKILL (signal 9)'])
      end

      context 'with hits on stdout' do
        let(:out) { "#{file}:3 plum/pit too ripe\n" }

        it 'returns one line with the status as reason' do
          expect(described_class.check(profile, file))
            .to eq(['eli: pid 123 SIGKILL (signal 9)'])
        end
      end
    end
  end
end
