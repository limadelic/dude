require_relative '../../../../spec_helper'
require 'dude/start/uninstall/roster_file'

module Dude
  module Start
    describe Uninstall::RosterFile do
      let(:path) { '/h/dude/roster.json' }
      let(:copy) { '/f/dude/roster.json' }
      let(:store) { Object.new }
      let(:lock) { Object.new }
      let(:sut) { described_class.new('/h', '/f', lock:) }
      let(:roster) { { 'silos' => { 'a' => {}, 'b' => {} }, 'doms' => {} } }
      let(:text) { JSON.generate(roster) }

      before do
        stub(Claude::Settings::SettingsFile).new(path) { store }
      end

      context 'when the lock does not run the work' do
        before do
          stub(Files).exist?(path) { true }
          stub(lock).hold
          dont_allow(Files).read(path)
          dont_allow(store).write
        end

        it('reads and writes nothing without the lock') { sut.run(['a'], []) }
      end

      context 'when the lock does not run the move' do
        before do
          stub(Files).exist?(path) { true }
          stub(lock).hold
          dont_allow(Files).read(path)
          dont_allow(Uninstall::Mover).move(path, copy)
        end

        it('moves nothing without the lock') { sut.run(['a'], []) }
      end

      context 'when the lock runs the work' do
        before do
          stub(Files).exist?(path) { true }
          stub(lock).hold { |&work| work.call }
          stub(Files).read(path) { text }
          mock(store).write({ 'dudes' => { 'b' => {} }, 'doms' => {} })
        end

        it('writes the roster without the gone dude') { sut.run(['a'], []) }
      end

      context 'when the roster empties' do
        let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => {} } }

        before do
          stub(Files).exist?(path) { true }
          stub(lock).hold { |&work| work.call }
          stub(Files).read(path) { text }
          dont_allow(store).write
          mock(Uninstall::Mover).move(path, copy) { true }
        end

        it('moves the roster') { sut.run(['a'], []) }
      end

      context 'when there is no roster' do
        before do
          stub(Files).exist?(path) { false }
          dont_allow(lock).hold
          mock(Uninstall::Mover).move(path, copy) { true }
        end

        it('takes no lock') { expect(sut.run(['a'], [])).to eq [] }
      end
    end
  end
end
