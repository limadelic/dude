require_relative '../../spec_helper'
require 'dude/uninstall/job_orders'

describe Dude::Uninstall::JobOrders do
  include RR::DSL

  let(:home) { '/h/.claude' }
  let(:folder) { '/f' }
  let(:state_path) { "#{home}/jobs/j1/state.json" }
  let(:order) { "#{home}/jobs/j1/order" }
  let(:target) { '/f/jobs/j1/order' }
  let(:git) { Object.new }
  let(:ids) { ['sess-a'] }
  let(:text) { JSON.generate('sessionId' => 'sess-a') }
  let(:present) { true }
  let(:tracked) { false }
  let(:sut) { described_class.new(home, folder, ids) }
  let(:notes) { sut.run }

  def stand_dir
    stub(Dir).glob("#{home}/jobs/*/state.json") { [state_path] }
  end

  def stand_files
    stub(File).read(state_path) { text }
    stub(File).exist?(order) { present }
  end

  def stand_git
    stub(Dude::Uninstall::GitCheck).new.with_no_args { git }
    stub(git).tracked?(order) { tracked }
  end

  context 'with the job files' do
    before do
      stand_dir
      stand_files
      stand_git
    end

    context 'with the order of a gone dude' do
      before { mock(Dude::Uninstall::Mover).move(order, target) { true } }

      it('moves the order') { expect(notes).to eq [] }
    end

    context 'with the order of another dude' do
      let(:text) { JSON.generate('sessionId' => 'sess-b') }

      before { dont_allow(Dude::Uninstall::Mover).move(order, target) }

      it('keeps the order') { expect(notes).to eq [] }
    end

    context 'with an order that cannot move' do
      let(:stuck_note) { 'jobs/j1/order (cannot move)' }

      before { mock(Dude::Uninstall::Mover).move(order, target) { false } }

      it('names the order') { expect(notes).to eq [stuck_note] }
    end

    context 'with a state that cannot be read' do
      let(:text) { raise Errno::EACCES }

      before { dont_allow(Dude::Uninstall::Mover).move(order, target) }

      it('skips the job') { expect(notes).to eq [] }
    end

    context 'with a state that is not JSON' do
      let(:text) { '{ nope' }

      before { dont_allow(Dude::Uninstall::Mover).move(order, target) }

      it('skips the job') { expect(notes).to eq [] }
    end

    context 'with a state that is a list' do
      let(:text) { '[1]' }

      before { dont_allow(Dude::Uninstall::Mover).move(order, target) }

      it('skips the job') { expect(notes).to eq [] }
    end

    context 'with no order' do
      let(:present) { false }

      before { dont_allow(Dude::Uninstall::Mover).move(order, target) }

      it('skips the job') { expect(notes).to eq [] }
    end

    context 'with a folder named like the order' do
      before do
        stub(File).file?(order) { false }
        mock(Dude::Uninstall::Mover).move(order, target) { true }
      end

      it('moves the folder named order') { expect(notes).to eq [] }
    end

    context 'with an order that git tracks' do
      let(:tracked) { true }
      let(:tracked_note) { 'jobs/j1/order (git tracks it or cannot check it)' }

      it('names the order') { expect(notes).to eq [tracked_note] }
    end
  end

  context 'with the default File' do
    before do
      stand_dir
      stand_git
      mock(File).exist?(order) { true }
      mock(File).read(state_path) { text }
      mock(Dude::Uninstall::Mover).move(order, target) { true }
    end

    it('reads the order from the disk') { expect(notes).to eq [] }
  end

  context 'with the default Dir' do
    before do
      stand_files
      stand_git
      mock(Dir).glob("#{home}/jobs/*/state.json") { [state_path] }
      mock(Dude::Uninstall::Mover).move(order, target) { true }
    end

    it('reads the jobs from the disk') { expect(notes).to eq [] }
  end

  context 'with the default GitCheck' do
    let(:tracked) { true }
    let(:tracked_note) { 'jobs/j1/order (git tracks it or cannot check it)' }

    before do
      stand_dir
      stand_files
      mock(Dude::Uninstall::GitCheck).new.with_no_args { git }
      stub(git).tracked?(order) { tracked }
    end

    it('asks git by default') { expect(notes).to eq [tracked_note] }
  end
end
