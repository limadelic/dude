require_relative '../../spec_helper'
require 'dude/uninstall/roster_file'
require 'dude/uninstall/dudes'

describe Dude::Uninstall::RosterFile do
  include RR::DSL

  let(:path) { '/h/dude/roster.json' }
  let(:copy) { '/f/dude/roster.json' }
  let(:name) { 'dude/roster.json' }
  let(:files) { Object.new }
  let(:tools) { Object.new }
  let(:store) { Object.new }
  let(:git) { Object.new }
  let(:lock) { Object.new }
  let(:sut) { described_class.new('/h', '/f', files:, tools:, lock:) }
  let(:exists) { true }
  let(:link) { false }
  let(:tracked) { false }
  let(:roster) { { 'silos' => { 'a' => {}, 'b' => {} }, 'doms' => {} } }
  let(:text) { JSON.generate(roster) }

  before do
    stub(files).exist?(path) { exists }
    stub(files).symlink?(path) { link }
    stub(files).read(path) { text }
    stub(lock).hold { |&work| work.call }
    stub(git).tracked?(path) { tracked }
    stub(Dude::Uninstall::GitCheck).new.with_no_args { git }
    stub(Dude::Settings::SettingsFile).new(path) { store }
  end

  context 'with no roster' do
    let(:exists) { false }

    it('has no rows') { expect(sut.rows).to eq({}) }
    it('has nothing to stop') { expect(sut.stop(['a'], [])).to eq [] }
  end

  context 'with a roster that is a folder' do
    let(:text) { raise Errno::EISDIR }

    it('has nil rows') { expect(sut.rows).to be_nil }
  end

  context 'with a roster that is a list' do
    let(:text) { '[1]' }

    it('has nil rows') { expect(sut.rows).to be_nil }
  end

  context 'with a roster that is null' do
    let(:text) { 'null' }

    it('has nil rows') { expect(sut.rows).to be_nil }
  end

  context 'with a roster that is broken JSON' do
    let(:text) { '{' }

    before do
      dont_allow(Dude::Uninstall::Mover).move(path, copy)
      dont_allow(tools).cp(path, copy)
    end

    it('has nil rows') { expect(sut.rows).to be_nil }
    it('keeps the roster on stop') { expect(sut.stop(['a'], [])).to eq [name] }
  end

  context 'with dudes that is not a hash' do
    let(:roster) { { 'silos' => [1], 'doms' => {} } }

    it('has nil rows') { expect(sut.rows).to be_nil }
    it('keeps the roster on stop') { expect(sut.stop(['a'], [])).to eq [name] }
  end

  context 'with doms that is not a hash' do
    let(:roster) { { 'silos' => {}, 'doms' => [1] } }

    it('has no doms') { expect(sut.doms).to eq({}) }
  end

  context 'with a dom that is not a hash' do
    let(:roster) do
      { 'silos' => {}, 'doms' => { 'd' => { 'path' => '/p' }, 'e' => 1 } }
    end

    let(:kept) { { 'd' => { 'path' => '/p' } } }

    it('has the doms that are hashes') { expect(sut.doms).to eq(kept) }
  end

  context 'with a dude row' do
    let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => {} } }

    it('has the rows') { expect(sut.rows).to eq('a' => {}) }
  end

  context 'with no doms key' do
    let(:roster) { { 'silos' => { 'a' => {} } } }

    it('has the rows') { expect(sut.rows).to eq('a' => {}) }
  end

  context 'with another key that is an empty list' do
    let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => {}, 'x' => [] } }

    before { mock(Dude::Uninstall::Mover).move(path, copy) { true } }

    it('moves the roster') { expect(sut.run(['a'], [])).to eq [] }
  end

  context 'with every dude row and dom row gone' do
    let(:roster) do
      { 'silos' => { 'a' => { 'home' => '/x' } }, 'doms' => { 'd' => {} } }
    end

    before { dont_allow(tools).mkdir_p('/f/dude') }

    it('has no note on stop') { expect(sut.stop(['a'], ['d'])).to be_nil }

    context 'when it runs' do
      before { mock(Dude::Uninstall::Mover).move(path, copy) { true } }

      it('moves the roster') { expect(sut.run(['a'], ['d'])).to eq [] }
    end
  end

  context 'with only doms that went' do
    let(:roster) { { 'silos' => {}, 'doms' => { 'd' => {} } } }

    before { mock(Dude::Uninstall::Mover).move(path, copy) { true } }

    it('moves the roster') { expect(sut.run([], ['d'])).to eq [] }
  end

  context 'with another key that is an empty hash' do
    let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => {}, 'x' => {} } }

    before { mock(Dude::Uninstall::Mover).move(path, copy) { true } }

    it('moves the roster') { expect(sut.run(['a'], [])).to eq [] }
  end

  context 'with another key that has a row' do
    let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => {}, 'x' => ['y'] } }

    before do
      dont_allow(Dude::Uninstall::Mover).move(path, copy)
      mock(store).write({ 'silos' => {}, 'doms' => {}, 'x' => ['y'] })
    end

    it('cuts the row and keeps the key') { expect(sut.run(['a'], [])).to eq [] }
  end

  context 'with rows that went and rows that stay' do
    let(:roster) do
      {
        'silos' => { 'a' => {}, 'b' => { 'x' => 1 }, 'c' => {} },
        'doms' => { 'd' => {}, 'e' => {} }
      }
    end

    context 'when it stops' do
      before do
        mock(tools).mkdir_p('/f/dude')
        mock(tools).cp(path, copy)
        dont_allow(store).write
      end

      it('has no note') { expect(sut.stop(['a'], ['d'])).to be_nil }
    end

    context 'when it runs' do
      let(:left) do
        {
          'silos' => { 'b' => { 'x' => 1 }, 'c' => {} },
          'doms' => { 'e' => {} }
        }
      end

      before { mock(store).write(left) }

      it('cuts what went') { expect(sut.run(['a'], ['d'])).to eq [] }
    end
  end

  context 'with every dude row gone and another top key' do
    let(:roster) do
      { 'silos' => { 'a' => {} }, 'doms' => { 'd' => {} }, 'x' => 'keep' }
    end

    before { mock(store).write({ 'silos' => {}, 'doms' => {}, 'x' => 'keep' }) }

    it('keeps the other top key') { expect(sut.run(['a'], ['d'])).to eq [] }
  end

  context 'with a dom that stays' do
    let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => { 'd' => {} } } }

    before { mock(store).write({ 'silos' => {}, 'doms' => { 'd' => {} } }) }

    it('cuts the row and keeps the dom') { expect(sut.run(['a'], [])).to eq [] }
  end

  context 'with nothing gone' do
    let(:roster) do
      { 'silos' => { 'a' => {}, 'b' => {} }, 'doms' => { 'd' => {} } }
    end

    before { dont_allow(store).write }

    it('names the roster') { expect(sut.stop([], [])).to eq [name] }
  end

  context 'with a roster that cannot move' do
    let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => {} } }
    let(:stuck) { "#{name} (cannot move)" }

    before { stub(Dude::Uninstall::Mover).move(path, copy) { false } }

    it('names it as cannot move') { expect(sut.run(['a'], [])).to eq [stuck] }
  end

  context 'with a roster that cannot be copied' do
    let(:stuck) { "#{name} (cannot copy)" }

    before do
      stub(tools).mkdir_p('/f/dude')
      stub(tools).cp(path, copy) { raise Errno::EACCES }
      dont_allow(store).write
    end

    it('names it as cannot copy') { expect(sut.stop(['a'], [])).to eq [stuck] }
  end

  context 'with a roster that is a link' do
    let(:link) { true }
    let(:stuck) { "#{name} (a link, not a file)" }

    before { dont_allow(files).read(path) }

    it('names it, no read') { expect(sut.stop(['a'], [])).to eq [stuck] }
  end

  context 'when it runs without a copy' do
    before do
      dont_allow(tools).cp(path, copy)
      dont_allow(tools).mkdir_p('/f/dude')
      mock(store).write({ 'silos' => { 'b' => {} }, 'doms' => {} })
    end

    it('has no note when it cuts') { expect(sut.run(['a'], [])).to eq [] }
  end

  context 'with a roster that cannot be written' do
    let(:stuck) { "#{name} (cannot write)" }

    let(:left) { { 'silos' => { 'b' => {} }, 'doms' => {} } }

    before do
      mock(store).write(left) { raise Errno::EACCES }
      dont_allow(Dude::Uninstall::Mover).move(path, copy)
    end

    it('names it on EACCES') { expect(sut.run(['a'], [])).to eq [stuck] }
  end

  context 'with a full disk' do
    let(:stuck) { "#{name} (cannot write)" }

    let(:left) { { 'silos' => { 'b' => {} }, 'doms' => {} } }

    before do
      mock(store).write(left) { raise Errno::ENOSPC }
      dont_allow(Dude::Uninstall::Mover).move(path, copy)
    end

    it('names it on ENOSPC') { expect(sut.run(['a'], [])).to eq [stuck] }
  end

  context 'with a roster that git tracks' do
    let(:tracked) { true }

    it('keeps the roster') { expect(sut.stop(['a'], [])).to eq [name] }
  end

  context 'with the default files' do
    let(:sut) { described_class.new('/h', '/f') }

    before do
      mock(File).exist?(path) { true }
      mock(File).read(path) { text }
    end

    it('has the rows') { expect(sut.rows).to eq('a' => {}, 'b' => {}) }
  end

  context 'with the default tools' do
    let(:sut) { described_class.new('/h', '/f', files:) }

    before do
      mock(FileUtils).mkdir_p('/f/dude')
      mock(FileUtils).cp(path, copy)
    end

    it('copies the roster') { expect(sut.stop(['a'], [])).to be_nil }
  end

  context 'with the default lock' do
    let(:sut) { described_class.new('/h', '/f', files:, tools:) }

    before { mock(Dude::Dudes::Roster::Lock).new(path) { lock } }

    it('makes lock, has rows') { expect(sut.rows).to eq('a' => {}, 'b' => {}) }
  end

  describe 'the lock' do
    let(:events) { [] }
    let(:held) { %i[hold read write release] }
    let(:order) { record { sut.run(['a'], []) } }

    def record(&action)
      action.call
      events
    end

    before do
      stub(lock).hold do |&work|
        events << :hold
        work.call
        events << :release
      end
      stub(files).read(path) do
        events << :read
        text
      end
      stub(store).write { events << :write }
    end

    it('reads and cuts inside it') { expect(order).to eq(held) }

    context 'when the roster empties' do
      let(:roster) { { 'silos' => { 'a' => {} }, 'doms' => {} } }
      let(:held) { %i[hold read move release] }

      before do
        stub(Dude::Uninstall::Mover).move(path, copy) do
          events << :move
          true
        end
      end

      it('moves the roster inside it') { expect(order).to eq(held) }
    end

    context 'with no roster' do
      let(:exists) { false }

      before do
        dont_allow(lock).hold
        mock(Dude::Uninstall::Mover).move(path, copy) { true }
      end

      it('takes no lock') { expect(sut.run(['a'], [])).to eq [] }
    end
  end
end
