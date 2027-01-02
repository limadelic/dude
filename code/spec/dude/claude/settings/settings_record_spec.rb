require_relative '../../../spec_helper'
require 'dude/claude/settings/settings_record'

module Dude
  module Claude
    module Settings
      describe SettingsRecord do
        let(:path) { '/h/dude/settings.json' }
        let(:store) { Object.new }
        let(:exists) { true }
        let(:record) { {} }
        let(:sut) { described_class.new(path) }
        let(:entry) do
          { 'type' => 'command', 'command' => '/opt/dude bar', 'padding' => 0 }
        end
        let(:recap) do
          { 'event' => 'PreCompact', 'command' => '/opt/dude recap' }
        end
        let(:timeout) { { 'default' => 7 } }
        let(:kept) { { 'pictures' => ['walter'] } }

        before do
          stub(SettingsFile).new(path) { store }
          stub(store).read { record }
          stub(store).hold { |&block| block.call }
          stub(Files).exist?(path) { exists }
        end

        describe 'the pictures of a dude' do
          context 'with a status line' do
            let(:record) { kept }

            before { mock(store).write(kept.merge('statusLine' => entry)) }

            it('keeps them') { sut.put('statusLine', entry) }
          end

          context 'with the status line gone' do
            let(:record) { kept.merge('statusLine' => entry) }

            before { mock(store).write(kept) }

            it('keeps them') { sut.put('statusLine', nil) }
          end

          context 'with hooks added' do
            let(:record) { kept }

            before { mock(store).write(kept.merge('hooks' => [recap])) }

            it('keeps them') { sut.put('hooks', [recap]) }
          end

          context 'with hooks gone' do
            let(:record) { kept.merge('hooks' => [recap]) }

            before { mock(store).write(kept) }

            it('keeps them') { sut.put('hooks', nil) }
          end
        end

        describe '#part' do
          context 'with the part in the record' do
            let(:record) { { 'timeout' => timeout } }

            it('is read') { expect(sut.part('timeout')).to eq timeout }
          end

          context 'with no such part' do
            it('is nil') { expect(sut.part('timeout')).to be_nil }
          end
        end

        describe '#put' do
          context 'with a part set' do
            let(:record) { kept }

            before { mock(store).write(kept.merge('timeout' => timeout)) }

            it('keeps the rest') { sut.put('timeout', timeout) }
          end

          context 'with an empty value' do
            let(:record) { kept.merge('timeout' => timeout) }

            before { mock(store).write(kept) }

            it('cuts the part') { sut.put('timeout', nil) }
          end

          context 'when the last part is cut' do
            let(:record) { { 'timeout' => timeout } }

            before { mock(Files).delete(path) }

            it('removes the file') { sut.put('timeout', nil) }
          end

          context 'when the file is gone' do
            let(:exists) { false }
            let(:record) { { 'timeout' => timeout } }

            before { dont_allow(Files).delete }

            it('has no file to remove') { sut.put('timeout', nil) }
          end

          context 'when nothing changes' do
            before do
              dont_allow(store).write
              dont_allow(Files).delete
            end

            it('writes nothing') { sut.put('timeout', nil) }
          end

          context 'with a block' do
            let(:record) { kept.merge('timeout' => timeout) }
            let(:more) { timeout.merge('x' => 1) }

            def with_x(part) = part.merge('x' => 1)

            before { mock(store).write(kept.merge('timeout' => more)) }

            it('hands over the old part') { sut.put('timeout') { with_x(_1) } }
          end
        end

        describe 'the hold' do
          context 'when the hold does not yield' do
            before do
              stub(store).hold
              dont_allow(store).read
              dont_allow(store).write
            end

            it('reads and writes in the hold') { sut.put('timeout', nil) }
          end
        end

        describe 'the default path' do
          let(:sut) { described_class.new }

          before do
            mock(Env).claude { '/h' }
          end

          it('keeps the record under the home') { sut.put('timeout', nil) }
        end

        describe 'the default files' do
          let(:sut) { described_class.new(path) }
          let(:record) { { 'statusLine' => entry } }

          before do
            mock(Files).exist?(path) { true }
            mock(Files).delete(path)
          end

          it('deletes the file through File') { sut.put('statusLine', nil) }
        end
      end
    end
  end
end
