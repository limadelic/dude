require_relative '../spec_helper'
require_relative '../../lib/dude/eli'
require 'eli'

describe Dude::Eli do
  include RR::DSL

  let(:file) { '/fixture/plum/CLAUDE.local.md' }
  let(:argv) { ['local', 'gig', file] }
  let(:cli) { Object.new }
  let(:code) { 0 }
  let(:out) { '' }
  let(:err) { '' }

  before do
    stub(::Eli::CLI).new(argv) { cli }
    stub(cli).run do
      $stdout.print out
      $stderr.print err
      code
    end
  end

  describe '.argv' do
    it 'is local with the word and the file' do
      expect(described_class.argv(file, ['gig'])).to eq(argv)
    end

    it 'is local with the file when there is no word' do
      expect(described_class.argv(file, [])).to eq(['local', file])
    end
  end

  describe '.local' do
    let(:code) { 2 }
    let(:out) { "#{file}:3 plum/pit too ripe\n" }
    let(:err) { "bad .eli.yml\n" }

    it 'prints the output and the error as elint does' do
      expect { described_class.local(argv) }
        .to output(out).to_stdout
        .and output(err).to_stderr
    end

    it 'returns the code of elint' do
      expect(described_class.local(argv)).to eq(2)
    end

    context 'when the local is in the home' do
      let(:file) { "#{Dir.home}/plum/CLAUDE.local.md" }
      let(:code) { 1 }
      let(:out) { "#{file}:3 plum/pit too ripe\n" }
      let(:err) { '' }

      it 'prints the home as a tilde' do
        expect { described_class.local(argv) }
          .to output("~/plum/CLAUDE.local.md:3 plum/pit too ripe\n").to_stdout
      end
    end
  end

  describe '.check' do
    it 'returns no lines when eli exits 0' do
      expect(described_class.check(argv)).to eq([])
    end

    context 'when eli exits 1 with hits' do
      let(:code) { 1 }
      let(:out) { "#{file}:3 plum/pit too ripe\n#{file}:9 fig/jam too sweet\n" }

      it 'returns the hits as lines' do
        expect(described_class.check(argv))
          .to eq(
            ["#{file}:3 plum/pit too ripe", "#{file}:9 fig/jam too sweet"]
          )
      end
    end

    context 'when the hits are in the home' do
      let(:file) { "#{Dir.home}/plum/CLAUDE.local.md" }
      let(:code) { 1 }
      let(:out) { "#{file}:3 plum/pit too ripe\n" }

      it 'returns the hits with the home as a tilde' do
        expect(described_class.check(argv))
          .to eq(['~/plum/CLAUDE.local.md:3 plum/pit too ripe'])
      end
    end

    context 'when eli exits 2 with a reason on stderr' do
      let(:code) { 2 }
      let(:err) { "bad flag\n" }

      it 'returns one line with the reason' do
        expect(described_class.check(argv)).to eq(['eli: bad flag'])
      end
    end

    context 'when eli exits 1 with no output and no reason' do
      let(:code) { 1 }

      it 'returns one line with the exit code' do
        expect(described_class.check(argv)).to eq(['eli: exit 1'])
      end
    end

    context 'when eli raises' do
      before { stub(cli).run { raise 'no such file' } }

      it 'returns one line with the error' do
        expect(described_class.check(argv)).to eq(['eli: no such file'])
      end
    end

    it 'puts back the standard output and error' do
      out_before = $stdout
      err_before = $stderr
      described_class.check(argv)
      expect([$stdout, $stderr]).to eq([out_before, err_before])
    end
  end
end
