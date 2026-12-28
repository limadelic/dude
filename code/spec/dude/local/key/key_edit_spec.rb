require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/key/key_edit'

module Dude
  module Local
    module Key
      describe KeyEdit do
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
          mock(lock).call { |&block| block.call }
        end

        context 'when the file has an old line of the key' do
          before do
            stub(Files).read(file) { "- role: old\n" }
            mock(Files).write(file, "- role: nest\n")
          end

          it('writes the new line') { run }
        end

        context 'when the file already has the line' do
          before do
            stub(Files).read(file) { "- role: nest\n" }
            dont_allow(Files).write
          end

          it('writes nothing') { run }
        end

        context 'when the key is cut' do
          let(:words) { nil }

          before do
            stub(Files).read(file) { "- role: old\n" }
            mock(Files).write(file, '')
          end

          it('removes the line') { run }
        end

        context 'when the file cannot be read' do
          before do
            stub(Files).read(file) { raise Files::Refused }
            dont_allow(Files).write
          end

          it('refuses') { expect { run }.to raise_error(Refusal, cannot) }
        end
      end
    end
  end
end
