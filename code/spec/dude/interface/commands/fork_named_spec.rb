require_relative '../../../spec_helper'
require 'dude/interface/commands/new_command'

module Dude
  module Interface
    module Commands
      describe NewCommand do
        let(:sut) { described_class.new(words, registry) }
        let(:registry) { Object.new }
        let(:parentage) { Object.new }
        let(:fork) { 'oak ⑂ gone' }
        let(:line) { "#{fork} is a fork" }
        let(:words) { ['@', 'oak ⑂ gone', 'new', 'fork', 'feat'] }
        let(:oak) { { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' } }
        let(:gone) do
          {
            'id' => 'g1', 'parent' => 'oak', 'fork' => 'gone', 'dom' => 'plum',
            'removed' => true
          }
        end
        let(:live) do
          { 'id' => 'l1', 'parent' => 'oak', 'fork' => 'live', 'dom' => 'plum' }
        end
        let(:dudes) { { 'oak' => oak, 'oak ⑂ gone' => gone } }

        before do
          stub(registry).known_rows { dudes }
          stub(registry).parentage { parentage }
          stub(parentage).fork?('oak ⑂ gone') { true }
          stub(parentage).fork?('oak ⑂ live') { true }
          stub(parentage).fork_named?('oak', 'gone') { false }
          stub(parentage).fork_named?('oak', 'live') { false }
          stub(parentage).fork_named?('oak ⑂ gone', 'gone') { true }
          stub(parentage).fork_named?('oak ⑂ gone', 'live') { false }
          stub(parentage).fork_named?('oak ⑂ live', 'gone') { false }
          stub(parentage).fork_named?('oak ⑂ live', 'live') { true }
          dont_allow(Target::Selection).new
          dont_allow(Dudes::Birth::Forks::NewForks).new
        end

        def refusal
          sut.call
        rescue SystemExit => error
          error
        end

        shared_examples 'a refused fork' do
          before { dont_allow(Terminal).puts }

          it('fails with the fork line') { expect(refusal.message).to eq line }
          it('exits with status 1') { expect(refusal.status).to eq 1 }
          it('prints nothing') { refusal }
        end

        context 'a removed fork by full name' do
          it_behaves_like 'a refused fork'
        end

        context 'a live fork by full name, before the listing' do
          let(:fork) { 'oak ⑂ live' }
          let(:words) { ['@', 'oak ⑂ live', 'new', 'fork', 'feat'] }
          let(:dudes) { { 'oak' => oak, 'oak ⑂ live' => live } }

          it_behaves_like 'a refused fork'
        end

        context 'a removed fork named by suffix' do
          let(:words) { ['fork', 'gone', 'new', 'fork', 'feat'] }

          it_behaves_like 'a refused fork'
        end

        context 'a live fork named by suffix' do
          let(:fork) { 'oak ⑂ live' }
          let(:words) { ['fork', 'live', 'new', 'fork', 'feat'] }
          let(:dudes) { { 'oak' => oak, 'oak ⑂ live' => live } }

          it_behaves_like 'a refused fork'
        end

        context 'a live fork named by suffix beside a removed fork' do
          let(:fork) { 'oak ⑂ live' }
          let(:words) { ['fork', 'live', 'new', 'fork', 'feat'] }
          let(:dudes) do
            { 'oak' => oak, 'oak ⑂ gone' => gone, 'oak ⑂ live' => live }
          end

          it_behaves_like 'a refused fork'
        end

        context 'two forks named in one command' do
          let(:fork) { 'oak ⑂ live' }
          let(:words) {
            ['fork', 'gone', 'fork', 'live', 'new', 'fork', 'feat']
          }
          let(:dudes) do
            { 'oak' => oak, 'oak ⑂ live' => live, 'oak ⑂ gone' => gone }
          end

          it('names the live fork first') { expect(refusal.message).to eq line }
        end

        context 'a removed fork beside a live dude' do
          let(:words) { ['fork', 'gone', '@', 'oak', 'new', 'fork', 'feat'] }

          before { stub(parentage).fork?('oak') { false } }

          it('names the removed fork') { expect(refusal.message).to eq line }
        end
      end
    end
  end
end
