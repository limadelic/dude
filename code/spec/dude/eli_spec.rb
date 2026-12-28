require_relative '../spec_helper'
require_relative '../../lib/dude/eli'

module Dude
  describe Eli do
    let(:file) { '/fixture/plum/CLAUDE.local.md' }
    let(:argv) { ['local', 'gig', file] }
    let(:cli) { Object.new }
    let(:code) { 0 }
    let(:out) { '' }
    let(:err) { '' }
    let(:reply) do
      terminal.output.print out
      $stderr.print err
      code
    end

    before { require 'eli' }

    def elint
      stub(::Eli::CLI).new(argv) { cli }
      stub(cli).run { reply }
    end

    describe '.lint' do
      let(:cli) { Object.new }
      let(:lint) { described_class.lint(['pr', 'walter']) }

      before { mock(::Eli::CLI).new(['pr', 'walter']) { cli } }
      before { mock(cli).run { 1 } }

      it('gives back the answer of the cli') { expect(lint).to eq(1) }
    end

    describe '.sections' do
      let(:sections) { described_class.sections('local') }

      before { require 'eli/template' }
      before { stub(::Eli::Template).sections('local') { ['Gig'] } }

      it('gives the template sections') { expect(sections).to eq(['Gig']) }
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
      let(:local) { described_class.local(argv) }

      before { elint }

      context 'when elint prints hits' do
        let(:out) { "#{file}:3 plum/pit too ripe\n" }

        before { mock(terminal).print(out) }

        it('prints them') { local }
      end

      context 'when elint prints an error' do
        let(:err) { "bad .eli.yml\n" }

        it('prints the error') { expect { local }.to output(err).to_stderr }
      end

      context 'when elint exits 2' do
        let(:code) { 2 }

        it('returns the code') { expect(local).to eq(2) }
      end

      context 'when the local is in the home' do
        let(:out) { "/fixture/home/plum:3 plum/pit too ripe\n" }
        let(:short) { "~/plum:3 plum/pit too ripe\n" }

        before do
          stub(Homes).tilde(out) { short }
          mock(terminal).print(short)
        end

        it 'prints the home as a tilde' do
          local
        end
      end
    end

    describe '.check' do
      let(:check) { described_class.check(argv) }

      before { elint }

      it('returns no lines when elint exits 0') { expect(check).to eq([]) }

      context 'when elint exits 1 with hits' do
        let(:code) { 1 }
        let(:hits) { ['plum:3 plum/pit too ripe', 'plum:9 fig/jam too sweet'] }
        let(:out) { "#{hits.join("\n")}\n" }

        it('returns the hits as lines') { expect(check).to eq(hits) }
      end

      context 'when the hits are in the home' do
        let(:code) { 1 }
        let(:out) { "/fixture/home/plum:3 plum/pit too ripe\n" }
        let(:short) { '~/plum:3 plum/pit too ripe' }

        before { stub(Homes).tilde(out) { "#{short}\n" } }

        it 'returns the hits with the home as a tilde' do
          expect(check).to eq([short])
        end
      end

      context 'when elint exits 2 with a reason on stderr' do
        let(:code) { 2 }
        let(:err) { "bad flag\n" }

        it('returns the reason') { expect(check).to eq(['eli: bad flag']) }
      end

      context 'when elint exits 2 with hits and a reason' do
        let(:code) { 2 }
        let(:out) { "plum:3 plum/pit too ripe\n" }
        let(:err) { "bad flag\n" }

        it('returns only the reason') { expect(check).to eq(['eli: bad flag']) }
      end

      context 'when elint exits 1 with no output and no reason' do
        let(:code) { 1 }

        it('returns the exit code') { expect(check).to eq(['eli: exit 1']) }
      end

      context 'when elint crashes' do
        let(:reply) { raise 'boom' }

        it('returns the error') { expect(check).to eq(['eli: boom']) }

        it 'puts back the standard output and error' do
          expect { check }.not_to(change { [$stdout, $stderr] })
        end
      end
    end
  end
end
