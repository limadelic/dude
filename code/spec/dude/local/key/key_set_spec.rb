require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/key/key_set'

module Dude
  module Local
    module Key
      describe KeySet do
        let(:sut) { described_class.new(file, 'role', words, lock: locks) }
        let(:run) { sut.call }
        let(:words) { 'nest' }
        let(:file) { '/fixture/silo/CLAUDE.local.md' }
        let(:locks) { Object.new }
        let(:lock) { Object.new }
        let(:cannot) { "cannot read #{file}" }

        before do
          stub(locks).key(file) { '/locks/silo.lock' }
          stub(locks).new('/locks/silo.lock') { lock }
          stub(lock).call { |&block| block.call }
        end

        context 'when the file has an old line of the key' do
          before do
            stub(Files).read(file) { "- role: old\n" }
            mock(Text).write(file, "- role: nest\n")
          end

          it('writes the new line') { run }

          it('gives back nothing') { expect(run).to be_nil }
        end

        context 'when the file already has the line' do
          before do
            stub(Files).read(file) { "- role: nest\n" }
            dont_allow(Text).write
          end

          it('writes nothing') { run }
        end

        context 'when the key is cut' do
          let(:words) { nil }

          before do
            stub(Files).read(file) { "- role: old\n" }
            mock(Text).write(file, '')
          end

          it('removes the line') { run }

          it('gives back the row') { expect(run).to eq('1  role: old') }
        end

        context 'when the file cannot be read' do
          before do
            stub(Files).read(file) { raise Files::Refused }
            dont_allow(Text).write
          end

          it('refuses') { expect { run }.to raise_error(Refusal, cannot) }
        end

        context 'when the lock does not yield' do
          before do
            stub(lock).call
            dont_allow(Files).read(file)
            dont_allow(Files).write
          end

          it('reads and writes only in the lock') { run }
        end
      end
    end
  end
end
