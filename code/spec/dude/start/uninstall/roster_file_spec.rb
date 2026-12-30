require_relative '../../../spec_helper'
require 'dude/start/uninstall/roster_file'
require 'dude/start/uninstall/eviction'

module Dude
  module Start
    describe Uninstall::RosterFile do
      def self.reads = before { stub(Files).read(path) { text } }

      let(:path) { '/h/dude/roster.json' }
      let(:copy) { '/f/dude/roster.json' }
      let(:name) { 'dude/roster.json' }
      let(:store) { Object.new }
      let(:git) { Object.new }
      let(:lock) { Object.new }
      let(:sut) { described_class.new('/h', '/f', lock:) }
      let(:exists) { true }
      let(:link) { false }
      let(:tracked) { false }
      let(:roster) { { 'silos' => { 'a' => {}, 'b' => {} }, 'doms' => {} } }
      let(:text) { JSON.generate(roster) }

      before do
        stub(Files).exist?(path) { exists }
        stub(Files).symlink?(path) { link }
        stub(lock).hold { |&work| work.call }
        stub(git).tracked?(path) { tracked }
        stub(Uninstall::GitCheck).new.with_no_args { git }
        stub(Claude::Settings::SettingsFile).new(path) { store }
      end

      context 'with no roster' do
        let(:exists) { false }

        it('has no rows') { expect(sut.rows).to eq({}) }
        it('has nothing to stop') { expect(sut.stop(['a'], [])).to eq [] }
      end

      context 'with a roster that is a link' do
        let(:link) { true }
        let(:stuck) { "#{name} (a link, not a file)" }

        before { dont_allow(Files).read(path) }

        it('names it, no read') { expect(sut.stop(['a'], [])).to eq [stuck] }
      end

      context 'with the default files' do
        let(:sut) { described_class.new('/h', '/f') }

        before do
          mock(Files).exist?(path) { true }
          mock(Files).read(path) { text }
        end

        it('has the rows') { expect(sut.rows).to eq('a' => {}, 'b' => {}) }
      end

      context 'with a roster that is a folder' do
        before { stub(Files).text(path) { nil } }

        it('has nil rows') { expect(sut.rows).to be_nil }
      end

      context 'with a roster that is a list' do
        reads
        let(:text) { '[1]' }

        it('has nil rows') { expect(sut.rows).to be_nil }
      end

      context 'with a roster that is null' do
        reads
        let(:text) { 'null' }

        it('has nil rows') { expect(sut.rows).to be_nil }
      end

      context 'with a roster that is broken JSON' do
        reads
        let(:text) { '{' }

        before do
          dont_allow(Uninstall::Mover).move(path, copy)
          dont_allow(Files).cp(path, copy)
        end

        it('has nil rows') { expect(sut.rows).to be_nil }
        it('keeps the roster on stop') do
          expect(sut.stop(['a'], [])).to eq [name]
        end
      end

      context 'with a roster that has the dudes key' do
        reads
        let(:text) { '{"dudes": {"a": {}}, "doms": {}}' }

        it('has the rows') { expect(sut.rows).to eq('a' => {}) }
      end

      context 'with dudes that is not a hash' do
        reads
        let(:roster) { { 'silos' => [1], 'doms' => {} } }

        it('has nil rows') { expect(sut.rows).to be_nil }
        it('keeps the roster on stop') do
          expect(sut.stop(['a'], [])).to eq [name]
        end
      end

      context 'with doms that is not a hash' do
        reads
        let(:roster) { { 'silos' => {}, 'doms' => [1] } }

        it('has no doms') { expect(sut.doms).to eq({}) }
      end

      context 'with a dom that is not a hash' do
        reads
        let(:roster) do
          { 'silos' => {}, 'doms' => { 'd' => { 'path' => '/p' }, 'e' => 1 } }
        end

        let(:kept) { { 'd' => { 'path' => '/p' } } }

        it('has the doms that are hashes') { expect(sut.doms).to eq(kept) }
      end

      context 'with a dude row' do
        reads
        let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => {} } }

        it('has the rows') { expect(sut.rows).to eq('a' => {}) }
      end

      context 'with no doms key' do
        reads
        let(:roster) { { 'silos' => { 'a' => {} } } }

        it('has the rows') { expect(sut.rows).to eq('a' => {}) }
      end

      context 'with another key that is an empty list' do
        reads
        let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => {}, 'x' => [] } }

        before { mock(Uninstall::Mover).move(path, copy) { true } }

        it('moves the roster') { expect(sut.run(['a'], [])).to eq [] }
      end

      context 'with every dude row and dom row gone' do
        reads
        let(:roster) do
          { 'silos' => { 'a' => { 'home' => '/x' } }, 'doms' => { 'd' => {} } }
        end

        before { dont_allow(Files).mkdir_p('/f/dude') }

        it('has no note on stop') { expect(sut.stop(['a'], ['d'])).to be_nil }

        context 'when it runs' do
          before { mock(Uninstall::Mover).move(path, copy) { true } }

          it('moves the roster') { expect(sut.run(['a'], ['d'])).to eq [] }
        end
      end

      context 'with only doms that went' do
        reads
        let(:roster) { { 'silos' => {}, 'doms' => { 'd' => {} } } }

        before { mock(Uninstall::Mover).move(path, copy) { true } }

        it('moves the roster') { expect(sut.run([], ['d'])).to eq [] }
      end

      context 'with another key that is an empty hash' do
        reads
        let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => {}, 'x' => {} } }

        before { mock(Uninstall::Mover).move(path, copy) { true } }

        it('moves the roster') { expect(sut.run(['a'], [])).to eq [] }
      end

      context 'with another key that has a row' do
        reads
        let(:roster) do
          { 'silos' => { 'a' => {} }, 'doms' => {}, 'x' => ['y'] }
        end

        before do
          dont_allow(Uninstall::Mover).move(path, copy)
          mock(store).write({ 'dudes' => {}, 'doms' => {}, 'x' => ['y'] })
        end

        it('cuts the row and keeps the key') do
          expect(sut.run(['a'], [])).to eq []
        end
      end

      context 'with rows that went and rows that stay' do
        reads
        let(:roster) do
          {
            'silos' => { 'a' => {}, 'b' => { 'x' => 1 }, 'c' => {} },
            'doms' => { 'd' => {}, 'e' => {} }
          }
        end

        context 'when it stops' do
          before do
            mock(Files).mkdir_p('/f/dude')
            mock(Files).cp(path, copy)
            dont_allow(store).write
          end

          it('has no note') { expect(sut.stop(['a'], ['d'])).to be_nil }
        end

        context 'when it runs' do
          let(:left) do
            {
              'dudes' => { 'b' => { 'x' => 1 }, 'c' => {} },
              'doms' => { 'e' => {} }
            }
          end

          before { mock(store).write(left) }

          it('cuts what went') { expect(sut.run(['a'], ['d'])).to eq [] }
        end
      end

      context 'with every dude row gone and another top key' do
        reads
        let(:roster) do
          { 'silos' => { 'a' => {} }, 'doms' => { 'd' => {} }, 'x' => 'keep' }
        end

        before do
          mock(store).write({ 'dudes' => {}, 'doms' => {}, 'x' => 'keep' })
        end

        it('keeps the other top key') { expect(sut.run(['a'], ['d'])).to eq [] }
      end

      context 'with a dom that stays' do
        reads
        let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => { 'd' => {} } } }

        before { mock(store).write({ 'dudes' => {}, 'doms' => { 'd' => {} } }) }

        it('cuts the row and keeps the dom') do
          expect(sut.run(['a'], [])).to eq []
        end
      end

      context 'with nothing gone' do
        reads
        let(:roster) do
          { 'silos' => { 'a' => {}, 'b' => {} }, 'doms' => { 'd' => {} } }
        end

        before { dont_allow(store).write }

        it('names the roster') { expect(sut.stop([], [])).to eq [name] }
      end

      context 'with a roster that cannot move' do
        reads
        let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => {} } }
        let(:stuck) { "#{name} (cannot move)" }

        before { stub(Uninstall::Mover).move(path, copy) { false } }

        it('names it as cannot move') do
          expect(sut.run(['a'], [])).to eq [stuck]
        end
      end

      context 'with a roster that cannot be copied' do
        reads
        let(:stuck) { "#{name} (cannot copy)" }

        before do
          stub(Files).mkdir_p('/f/dude')
          stub(Files).cp(path, copy) { raise Files::Refused }
          dont_allow(store).write
        end

        it('names it as cannot copy') do
          expect(sut.stop(['a'], [])).to eq [stuck]
        end
      end

      context 'when it runs without a copy' do
        reads
        before do
          dont_allow(Files).cp(path, copy)
          dont_allow(Files).mkdir_p('/f/dude')
          mock(store).write({ 'dudes' => { 'b' => {} }, 'doms' => {} })
        end

        it('has no note when it cuts') { expect(sut.run(['a'], [])).to eq [] }
      end

      context 'with a roster that cannot be written' do
        reads
        let(:stuck) { "#{name} (cannot write)" }

        let(:left) { { 'dudes' => { 'b' => {} }, 'doms' => {} } }

        before do
          mock(store).write(left) { raise Files::Refused }
          dont_allow(Uninstall::Mover).move(path, copy)
        end

        it('names it on EACCES') { expect(sut.run(['a'], [])).to eq [stuck] }
      end

      context 'with a full disk' do
        reads
        let(:stuck) { "#{name} (cannot write)" }

        let(:left) { { 'dudes' => { 'b' => {} }, 'doms' => {} } }

        before do
          mock(store).write(left) do
            raise SystemCallError.new('No space left on device', 28)
          end
          dont_allow(Uninstall::Mover).move(path, copy)
        end

        it('names it on ENOSPC') { expect(sut.run(['a'], [])).to eq [stuck] }
      end

      context 'with a roster that git tracks' do
        reads
        let(:tracked) { true }

        it('keeps the roster') { expect(sut.stop(['a'], [])).to eq [name] }
      end

      context 'with the default copy' do
        let(:sut) { described_class.new('/h', '/f', lock:) }

        before do
          stub(Files).exist?(path) { true }
          stub(Files).symlink?(path) { false }
          stub(Files).read(path) { text }
          mock(Files).mkdir_p('/f/dude')
          mock(Files).cp(path, copy)
        end

        it('copies the roster') { expect(sut.stop(['a'], [])).to be_nil }
      end

      context 'with the default lock' do
        reads
        let(:sut) { described_class.new('/h', '/f') }

        before { mock(Uninstall::RosterFile::Lock).new(path) { lock } }

        it('makes lock, has rows') do
          expect(sut.rows).to eq('a' => {}, 'b' => {})
        end
      end
    end
  end
end
