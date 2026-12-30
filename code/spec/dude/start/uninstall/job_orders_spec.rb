require_relative '../../../spec_helper'
require 'dude/start/uninstall/job_orders'

module Dude
  module Start
    describe Uninstall::JobOrders do
      let(:home) { '/h/.claude' }
      let(:folder) { '/f' }
      let(:state_path) { "#{home}/jobs/j1/state.json" }
      let(:order) { "#{home}/jobs/j1/order" }
      let(:target) { '/f/jobs/j1/order' }
      let(:git) { Object.new }
      let(:ids) { ['sess-a'] }
      let(:own_state) { JSON.generate('sessionId' => 'sess-a') }
      let(:other_state) { JSON.generate('sessionId' => 'sess-b') }
      let(:present) { true }
      let(:tracked) { false }
      let(:sut) { described_class.new(home, folder, ids) }
      let(:notes) { sut.run }

      def stand_dir
        stub(Files).glob("#{home}/jobs/*/state.json") { [state_path] }
      end

      def stand_order
        stub(Files).file?(order) { present }
      end

      def stand_state(state)
        stub(Files).text(state_path) { state }
      end

      def stand_git
        stub(Uninstall::GitCheck).new.with_no_args { git }
        stub(git).tracked?(order) { tracked }
      end

      context 'with the job files' do
        before do
          stand_dir
          stand_order
          stand_git
        end

        context 'with the order of a gone dude' do
          before do
            stand_state(own_state)
            mock(Uninstall::Mover).move(order, target) { true }
          end

          it('moves the order') { expect(notes).to eq [] }
        end

        context 'with the order of another dude' do
          before do
            stand_state(other_state)
            dont_allow(Uninstall::Mover).move(order, target)
          end

          it('keeps the order') { expect(notes).to eq [] }
        end

        context 'with an order that cannot move' do
          let(:stuck_note) { 'jobs/j1/order (cannot move)' }

          before do
            stand_state(own_state)
            mock(Uninstall::Mover).move(order, target) { false }
          end

          it('names the order') { expect(notes).to eq [stuck_note] }
        end

        context 'with a state that cannot be read' do
          before do
            stub(Files).text(state_path) { nil }
            dont_allow(Uninstall::Mover).move(order, target)
          end

          it('skips the job whose state cannot be read') do
            expect(notes).to eq []
          end
        end

        context 'with a state that is not JSON' do
          before do
            stand_state('{ nope')
            dont_allow(Uninstall::Mover).move(order, target)
          end

          it('skips the job whose state is not JSON') { expect(notes).to eq [] }
        end

        context 'with a state that is a list' do
          before do
            stand_state('[1]')
            dont_allow(Uninstall::Mover).move(order, target)
          end

          it('skips the job whose state is a list') { expect(notes).to eq [] }
        end

        context 'with no order' do
          let(:present) { false }

          before do
            stand_state(own_state)
            dont_allow(Uninstall::Mover).move(order, target)
          end

          it('skips the job with no order') { expect(notes).to eq [] }
        end

        context 'with an order that git tracks' do
          let(:tracked) { true }
          let(:tracked_note) do
            'jobs/j1/order (git tracks it or cannot check it)'
          end

          before { stand_state(own_state) }

          it('names the order') { expect(notes).to eq [tracked_note] }
        end
      end

      context 'with the default Files' do
        before do
          stand_dir
          stand_git
          mock(Files).file?(order) { true }
          mock(Files).text(state_path) { own_state }
          mock(Uninstall::Mover).move(order, target) { true }
        end

        it('checks the order via Files, then moves it') do
          expect(notes).to eq []
        end
      end

      context 'with the default Files for the order folder' do
        before do
          stand_order
          stand_state(own_state)
          stand_git
          mock(Files).glob("#{home}/jobs/*/state.json") { [state_path] }
          mock(Uninstall::Mover).move(order, target) { true }
        end

        it('reads the jobs from the disk') { expect(notes).to eq [] }
      end

      context 'with the default GitCheck' do
        let(:tracked) { true }
        let(:tracked_note) do
          'jobs/j1/order (git tracks it or cannot check it)'
        end

        before do
          stand_dir
          stand_order
          stand_state(own_state)
          mock(Uninstall::GitCheck).new.with_no_args { git }
          stub(git).tracked?(order) { tracked }
        end

        it('asks git by default') { expect(notes).to eq [tracked_note] }
      end
    end
  end
end
