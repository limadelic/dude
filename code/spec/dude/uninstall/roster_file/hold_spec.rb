require_relative '../../../spec_helper'
require 'dude/uninstall/roster_file'

describe Dude::Uninstall::RosterFile do
  include RR::DSL

  let(:path) { '/h/dude/roster.json' }
  let(:copy) { '/f/dude/roster.json' }
  let(:files) { Object.new }
  let(:tools) { Object.new }
  let(:store) { Object.new }
  let(:lock) { Object.new }
  let(:sut) { described_class.new('/h', '/f', files:, tools:, lock:) }
  let(:roster) { { 'silos' => { 'a' => {}, 'b' => {} }, 'doms' => {} } }
  let(:text) { JSON.generate(roster) }

  before do
    stub(Dude::Settings::SettingsFile).new(path) { store }
  end

  context 'when the lock does not run the work' do
    before do
      stub(files).exist?(path) { true }
      stub(lock).hold
      dont_allow(files).read(path)
      dont_allow(store).write
    end

    it('reads nothing') { sut.run(['a'], []) }
    it('writes nothing') { sut.run(['a'], []) }
  end

  context 'when the lock does not run the move' do
    let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => {} } }

    before do
      stub(files).exist?(path) { true }
      stub(lock).hold
      stub(files).read(path) { text }
      dont_allow(Dude::Uninstall::Mover).move(path, copy)
    end

    it('moves nothing without the lock') { sut.run(['a'], []) }
  end

  context 'when the lock runs the work' do
    before do
      stub(files).exist?(path) { true }
      stub(lock).hold { |&work| work.call }
      stub(files).read(path) { text }
    end

    after { sut.run(['a'], []) }

    it('writes the roster without the gone dude') do
      mock(store).write({ 'silos' => { 'b' => {} }, 'doms' => {} })
    end
  end

  context 'when the roster empties' do
    let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => {} } }

    before do
      stub(files).exist?(path) { true }
      stub(lock).hold { |&work| work.call }
      stub(files).read(path) { text }
      dont_allow(store).write
      mock(Dude::Uninstall::Mover).move(path, copy) { true }
    end

    it('moves the roster') { sut.run(['a'], []) }
  end

  context 'when there is no roster' do
    before do
      stub(files).exist?(path) { false }
      dont_allow(lock).hold
      mock(Dude::Uninstall::Mover).move(path, copy) { true }
    end

    it('takes no lock') { expect(sut.run(['a'], [])).to eq [] }
  end
end
