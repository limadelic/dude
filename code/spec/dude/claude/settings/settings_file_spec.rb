require_relative '../../../spec_helper'
require 'dude/claude/settings/settings_file'

module Dude
  module Claude
    module Settings
      describe SettingsFile do
        let(:path) { '/h/settings.json' }
        let(:target) { '/h/real.json' }
        let(:swap) { Object.new }
        let(:sut) { described_class.new(path, swap: swap) }
        let(:data) { { 'theme' => 'dark', 'env' => { 'A' => '1' } } }
        let(:body) do
          <<~JSON
            {
              "theme": "dark",
              "env": {
                "A": "1"
              }
            }
          JSON
        end
        let(:stat) { Object.new }
        let(:one) { "{\n  \"a\": 1\n}\n" }
        let(:exists) { true }

        describe '#read' do
          let(:raw) { '{}' }

          before { stub(Files).exist?(path) { exists } }

          context 'with no file' do
            let(:exists) { false }

            before { dont_allow(Files).read(path) }

            it('is an empty object') { expect(sut.read).to eq({}) }
          end

          context 'with a file' do
            before { stub(Files).read(path) { raw } }

            context 'that cannot be read' do
              let(:raw) { raise Files::Refused, path }

              it('fails') { expect { sut.read }.to raise_error(Files::Refused) }
            end

            context 'that is empty' do
              let(:raw) { '' }

              it('is an empty object') { expect(sut.read).to eq({}) }
            end

            context 'that is only blanks' do
              let(:raw) { " \n\t " }

              it('is an empty object') { expect(sut.read).to eq({}) }
            end

            context 'that is not valid JSON' do
              let(:raw) { '{ "a": ' }

              before do
                dont_allow(Files).write(path, '{}')
                dont_allow(swap).write
              end

              it('is nil') { expect(sut.read).to be_nil }

              it('keeps bytes') { sut.read }
            end

            context 'that is not an object' do
              let(:raw) { '[1, 2]' }

              it('is nil') { expect(sut.read).to be_nil }
            end

            context 'with keys in a row' do
              let(:raw) { '{"b": 1, "a": 2}' }

              it('keeps the keys in order') do
                expect(sut.read.keys).to eq(%w[b a])
              end
            end
          end
        end

        describe '#write' do
          before { stub(Files).exist?(path) { exists } }

          context 'with a new file' do
            let(:exists) { false }

            before { mock(swap).write(path, body, anything) }

            it('writes two space JSON with a newline at the end') do
              sut.write(data)
            end
          end

          context 'with a new file and its mode' do
            let(:exists) { false }

            before { mock(swap).write(path, one, 0o644) }

            it('makes a new file readable as 0644') { sut.write('a' => 1) }
          end

          context 'with an existing file' do
            before do
              stub(Files).realpath(path) { path }
              stub(Files).stat(path) { stat }
              stub(stat).mode { 0o100600 }
              mock(swap).write(path, one, 0o600)
            end

            it('keeps the mode of an existing file') { sut.write('a' => 1) }
          end

          context 'with an existing file that has a special bit in its mode' do
            before do
              stub(Files).realpath(path) { path }
              stub(Files).stat(path) { stat }
              stub(stat).mode { 0o104644 }
              mock(swap).write(path, one, 0o4644)
            end

            it('keeps the special bit of an existing file') do
              sut.write('a' => 1)
            end
          end

          context 'with a symlink' do
            before do
              stub(Files).realpath(path) { target }
              stub(Files).exist?(target) { true }
              stub(Files).stat(target) { stat }
              stub(stat).mode { 0o100644 }
              mock(swap).write(target, one, 0o644)
            end

            it('keeps a symlink and changes its target') { sut.write('a' => 1) }
          end
        end

        describe '#hold' do
          let(:lock) { Object.new }
          let(:held) { Object.new }
          let(:sut) { described_class.new(path, swap: swap, lock: lock) }

          before do
            mock(lock).key(path) { 'key' }
            mock(lock).new('key') { held }
            mock(held).call { |&block| block.call }
          end

          it('holds the lock of its file') { sut.hold { :ok } }
        end

        describe '#writable?' do
          before { mock(Files).writable?(path) { true } }

          it('asks the files') { expect(sut.writable?).to be(true) }
        end

        context 'with the default files' do
          let(:sut) { described_class.new(path, swap: swap) }

          before do
            stub(Files).exist?(path) { true }
            stub(Files).read(path) { '[1]' }
          end

          it('reads the file with File') { expect(sut.read).to be_nil }
        end

        context 'with the default swap' do
          let(:sut) { described_class.new(path) }

          before do
            stub(Swap).new.with_no_args { swap }
            stub(Files).exist?(path) { false }
            mock(swap).write(path, body, 0o644)
          end

          it('writes through a Swap by default') { sut.write(data) }
        end
      end
    end
  end
end
