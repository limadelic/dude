require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'
require_relative '../../lib/dude/dudes/tcr'
require_relative '../../lib/dude/compact/silo'

describe Dude::Helpers::Cli do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:tcr_instance) { Object.new }
  let(:dude) { Object.new }
  let(:dudes) { Object.new }
  let(:pub_instance) { Object.new }

  describe '#tcr' do
    before do
      stub(Dude::Dudes::Tcr).new { tcr_instance }
      stub(tcr_instance).run { true }
    end

    it 'exits with code 0 on success' do
      expect { sut.invoke(:tcr, %w[file.rb]) }.to(
        raise_error(SystemExit) do |error|
          expect(error.status).to eq(0)
        end
      )
    end

    it 'exits with code 1 on failure' do
      stub(tcr_instance).run { false }

      expect { sut.invoke(:tcr, %w[file.rb]) }.to(
        raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      )
    end

    it 'passes files to Tcr' do
      files = %w[lib/foo.rb]
      mock(Dude::Dudes::Tcr).new(files) { tcr_instance }

      expect { sut.invoke(:tcr, files) }.to raise_error(SystemExit)
    end
  end

  describe '#reply' do
    before do
      stub(Dude::Dudes::Dudes).new { dudes }
      stub(dudes).current { dude }
    end

    it 'calls reply on current dude with to and msg' do
      mock(dude).reply(to: 'sender', msg: 'hello back')

      sut.invoke(:reply, ['sender', 'hello back'])
    end

    it 'raises error when no dude is running' do
      stub(dudes).current { nil }

      expect { sut.invoke(:reply, ['sender', 'hello']) }.to raise_error(
        'No dude running'
      )
    end
  end

  describe '#pub' do
    before do
      stub(Dude::Dudes::Pub).new { pub_instance }
      stub(Dir).pwd { '/proj' }
      stub(pub_instance).pub { 'myicon' }
    end

    it 'calls Pub.new with current working directory' do
      mock(Dude::Dudes::Pub).new(target: '/proj') { pub_instance }

      sut.invoke(:pub, ['myicon'])
    end

    it 'calls pub method with name argument' do
      mock(pub_instance).pub('/proj', 'myicon') { 'myicon' }

      sut.invoke(:pub, ['myicon'])
    end

    it 'prints the returned name' do
      expect { sut.invoke(:pub, ['myicon']) }.to output("myicon\n").to_stdout
    end

    it 'uses nil as default name when not provided' do
      mock(pub_instance).pub('/proj', nil) { '/proj' }

      sut.invoke(:pub, [])
    end
  end

  describe '#compact' do
    let(:silo) { 'frumble ⑂ zim' }
    let(:compact_silo) { Object.new }
    let(:lines) { ['riley: ship the parser', 'Nov 18 7:33 PM blorp'] }

    before do
      stub(Dude::Compact::Silo).new(silo) { compact_silo }
      stub(compact_silo).call { lines }
    end

    it 'prints the compact of the silo' do
      expect { sut.invoke(:compact, [silo]) }.to output(
        "riley: ship the parser\nNov 18 7:33 PM blorp\n"
      ).to_stdout
    end

    context 'when the silo has a compact error' do
      let(:message) { 'compact error: no silo named zorb' }

      before do
        stub(compact_silo).call { raise Dude::Compact::Agents::Error, message }
      end

      def run_compact
        sut.invoke(:compact, [silo])
      rescue SystemExit
        nil
      end

      it 'prints the error to stderr' do
        expect { run_compact }.to output("#{message}\n").to_stderr
      end

      it 'exits with code 1' do
        expect { sut.invoke(:compact, [silo]) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end
    end

    context 'when the silo has a transcript error' do
      let(:message) { 'compact error: no transcript for zorb-session' }

      before do
        stub(compact_silo).call { raise Dude::Compact::Transcript::Error, message }
      end

      def run_compact
        sut.invoke(:compact, [silo])
      rescue SystemExit
        nil
      end

      it 'prints the error to stderr' do
        expect { run_compact }.to output("#{message}\n").to_stderr
      end

      it 'exits with code 1' do
        expect { sut.invoke(:compact, [silo]) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end
    end

    context 'when the silo raises an unexpected error' do
      let(:message) { 'boom' }

      before do
        stub(compact_silo).call { raise RuntimeError, message }
      end

      it 'lets the error propagate' do
        expect { sut.invoke(:compact, [silo]) }.to(
          raise_error(RuntimeError, message)
        )
      end
    end
  end
end
