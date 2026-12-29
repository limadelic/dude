require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/predicates'

module Dude
  module Dudes
    module Lists
      describe Predicates do
        let(:parentage) { Object.new }
        let(:dons) { Object.new }
        let(:sut) { described_class.new(roster, dons, parentage) }
        let(:roster) do
          {
            'pine.kent' => { 'dom' => 'pine', 'type' => 'idol' },
            'pine.dash' => { 'dom' => 'pine', 'type' => 'core' },
            'oak' => { 'dom' => 'oak', 'type' => 'core' },
            'oak ⑂ sprout' => {
              'dom' => 'oak', 'parent' => 'oak', 'fork' => 'sprout'
            },
            'pine.kent ⑂ live' => {
              'dom' => 'pine', 'parent' => 'pine.kent', 'fork' => 'live'
            }
          }
        end
        let(:fig_roster) do
          {
            'otter ⑂ feat' => {
              'dom' => 'fig', 'parent' => 'otter', 'fork' => 'feat'
            },
            'crow' => { 'dom' => 'plum', 'type' => 'core' },
            'crow ⑂ feat' => {
              'dom' => 'fig ⑂ feat', 'parent' => 'crow', 'fork' => 'feat'
            },
            'reed ⑂ feat' => {
              'dom' => 'fig ⑂ bolt', 'parent' => 'reed', 'fork' => 'feat'
            },
            'figs ⑂ feat' => {
              'dom' => 'figs ⑂ feat', 'parent' => 'figs', 'fork' => 'feat'
            }
          }
        end
        let(:live) { 'pine.kent ⑂ live' }
        let(:sprout) { 'oak ⑂ sprout' }
        let(:crow) { 'crow ⑂ feat' }
        let(:fig_feat) { 'fig ⑂ feat' }
        let(:reed) { 'reed ⑂ feat' }
        let(:bolt) { 'fig ⑂ bolt' }
        let(:figs) { 'figs ⑂ feat' }
        let(:dash) { ['pine.dash', 'pine'] }
        let(:kent) { ['pine.kent', 'pine'] }
        let(:oak) { ['oak', 'oak'] }
        let(:oak_dash) { ['oak.dash', 'oak'] }
        let(:type) { nil }
        let(:forks) { false }
        let(:dom) { nil }
        let(:dudes) { [] }
        let(:globs) { [] }
        let(:fork_globs) { [] }
        let(:sets) { [] }
        let(:named) { nil }
        let(:groups) { [] }
        let(:preds) do
          sut.call(
            type: type, forks: forks, dom: dom, dudes: dudes, globs: globs,
            fork_globs: fork_globs, sets: sets, named: named, groups: groups
          )
        end

        def kept?(name, owner)
          preds.all? { |predicate| predicate.call(name, owner) }
        end

        context 'with no filter' do
          let(:preds) { sut.call }

          it('keeps any row') { expect(kept?('oak', 'oak')).to be true }
        end

        context 'with a type' do
          let(:type) { 'idol' }

          before do
            stub(parentage).kind('pine.kent') { 'idol' }
            stub(parentage).kind('oak') { 'core' }
          end

          it('keeps the type') { expect(kept?('pine.kent', 'pine')).to be true }
          it('leaves out another type') do
            expect(kept?('oak', 'oak')).to be false
          end
        end

        context 'with forks' do
          let(:forks) { true }

          before do
            stub(parentage).fork?(sprout) { true }
            stub(parentage).fork?('oak') { false }
          end

          it('keeps a fork') { expect(kept?(sprout, 'oak')).to be true }
          it('leaves out a dude') { expect(kept?('oak', 'oak')).to be false }
        end

        context 'with a dude or fork name' do
          let(:dudes) { [sprout] }

          it('keeps the named row') { expect(kept?(sprout, 'oak')).to be true }
          it('leaves out a row of another name') do
            expect(kept?(*dash)).to be false
          end
        end

        context 'with a name and no forks' do
          let(:named) { 'kent' }

          before do
            stub(parentage).named?('pine.kent', 'kent', false) { true }
            stub(parentage).named?(live, 'kent', false) { false }
          end

          it('keeps the dude that has the role') do
            expect(kept?(*kent)).to be true
          end
          it('leaves out a fork') { expect(kept?(live, 'pine')).to be false }
        end

        context 'with a name and forks' do
          let(:named) { 'kent' }
          let(:forks) { true }

          before do
            stub(parentage).fork?(live) { true }
            stub(parentage).fork?('pine.kent') { false }
            stub(parentage).named?(live, 'kent', true) { true }
          end

          it('keeps the fork of the role') do
            expect(kept?(live, 'pine')).to be true
          end
          it('leaves out the dude') do
            expect(kept?('pine.kent', 'pine')).to be false
          end
        end

        context 'with a dude and forks' do
          let(:dudes) { ['oak'] }
          let(:forks) { true }

          before do
            stub(parentage).fork?(sprout) { true }
            stub(parentage).fork?('oak') { false }
            stub(parentage).fork?(live) { true }
            stub(parentage).named?(sprout, 'oak', true) { true }
            stub(parentage).named?(live, 'oak', true) { false }
          end

          it('keeps the fork') { expect(kept?(sprout, 'oak')).to be true }
          it('leaves out the dude') { expect(kept?('oak', 'oak')).to be false }
          it('leaves out a fork of another dude') do
            expect(kept?(live, 'pine')).to be false
          end
        end

        context 'with a fork name and forks' do
          let(:dudes) { [sprout] }
          let(:forks) { true }

          before { stub(parentage).fork?(sprout) { true } }

          it('keeps the named fork') { expect(kept?(sprout, 'oak')).to be true }
        end

        context 'with a fork suffix as a group' do
          let(:groups) { ['sprout'] }

          before do
            stub(parentage).fork_named?(sprout, 'sprout') { true }
            stub(parentage).fork_named?(live, 'sprout') { false }
          end

          it('keeps the suffix') { expect(kept?(sprout, 'oak')).to be true }
          it('leaves out another suffix') do
            expect(kept?(live, 'pine')).to be false
          end
        end

        context 'with two fork suffixes as groups' do
          let(:groups) { %w[sprout live] }
          let(:roster) do
            super().merge(
              'pine.moss ⑂ live' => {
                'dom' => 'pine', 'parent' => 'pine.moss', 'fork' => 'live'
              }
            )
          end

          let(:moss) { 'pine.moss ⑂ live' }

          before do
            stub(parentage).fork_named?(moss, 'sprout') { false }
            stub(parentage).fork_named?(moss, 'live') { true }
          end

          it('keeps either suffix') { expect(kept?(moss, 'pine')).to be true }
        end

        context 'with a dom' do
          let(:dom) { 'pine' }

          it('keeps the dom') { expect(kept?('pine.dash', 'pine')).to be true }
          it('leaves out another dom') { expect(kept?(*oak)).to be false }
        end

        context 'with a glob' do
          let(:globs) { ['pine*'] }

          it('keeps the row the glob matches') do
            expect(kept?(*dash)).to be true
          end
          it('leaves out a row the glob misses') do
            expect(kept?(*oak)).to be false
          end
        end

        context 'with two globs' do
          let(:globs) { ['pine*', '*dash'] }

          it('keeps both matches') do
            expect(kept?('pine.dash', 'pine')).to be true
          end
          it('leaves out row of glob 1 only') do
            expect(kept?(*kent)).to be false
          end
          it('leaves out row of glob 2 only') do
            expect(kept?(*oak_dash)).to be false
          end
        end

        context 'with a fork glob on the fork' do
          let(:fork_globs) { ['spr*'] }

          before do
            stub(parentage).fork_named?(sprout, 'spr*') { true }
            stub(parentage).fork_named?('pine.dash', 'spr*') { false }
          end

          it('keeps the fork by glob') do
            expect(kept?(sprout, 'oak')).to be true
          end

          it('leaves out a row the glob misses') do
            expect(kept?(*dash)).to be false
          end
        end

        context 'with a fork glob on the full name' do
          let(:fork_globs) { ['oak*'] }

          before { stub(parentage).fork_named?(sprout, 'oak*') { true } }

          it('keeps the full name') { expect(kept?(sprout, 'oak')).to be true }
        end

        context 'with a set' do
          let(:sets) { [['pine.dash']] }

          it('keeps the set row') do
            expect(kept?('pine.dash', 'pine')).to be true
          end
          it('leaves out a row not in the set') do
            expect(kept?(*oak)).to be false
          end
        end

        context 'with a dom and a fork group' do
          let(:dom) { 'fig' }
          let(:groups) { ['feat'] }
          let(:roster) { super().merge(fig_roster) }

          before do
            stub(parentage).fork_named?('otter ⑂ feat', 'feat') { true }
            stub(parentage).fork_named?(crow, 'feat') { true }
            stub(parentage).fork_named?(reed, 'feat') { true }
            stub(parentage).fork_named?(figs, 'feat') { true }
          end

          it('keeps the dom row') do
            expect(kept?('otter ⑂ feat', 'fig')).to be true
          end
          it('keeps a fork in the dom') do
            expect(kept?(crow, fig_feat)).to be true
          end
          it('leaves out a fork of bolt') do
            expect(kept?(reed, bolt)).to be false
          end
          it('leaves out a longer dom') do
            expect(kept?(figs, figs)).to be false
          end
          it('leaves out no owner') { expect(kept?(crow, nil)).to be false }
        end

        context 'with a dom and two fork groups' do
          let(:dom) { 'fig' }
          let(:groups) { %w[feat bolt] }
          let(:roster) { super().merge(fig_roster) }

          before { stub(parentage).fork_named?(reed, 'feat') { true } }

          it('keeps either group') { expect(kept?(reed, bolt)).to be true }
        end

        context 'with the dom of the parent and a fork group' do
          let(:dom) { 'plum' }
          let(:groups) { ['feat'] }
          let(:roster) { super().merge(fig_roster) }

          before { stub(parentage).fork_named?(crow, 'feat') { true } }

          it('leaves out other doms') do
            expect(kept?(crow, fig_feat)).to be false
          end
        end

        context 'with a dom and a fork glob group' do
          let(:dom) { 'fig' }
          let(:groups) { ['fe*'] }
          let(:roster) { super().merge(fig_roster) }

          before { stub(parentage).fork_named?(crow, 'fe*') { true } }

          it('keeps a fork of the glob') do
            expect(kept?(crow, fig_feat)).to be true
          end
        end

        context 'with a dom and no fork group' do
          let(:dom) { 'fig' }
          let(:roster) { super().merge(fig_roster) }

          it('leaves out the fork') do
            expect(kept?(crow, fig_feat)).to be false
          end
          it('leaves out a plain row') do
            expect(kept?('gamma', nil)).to be false
          end
        end

        context 'with a dom and forks' do
          let(:dom) { 'fig' }
          let(:forks) { true }
          let(:roster) { super().merge(fig_roster) }

          before { stub(parentage).fork?(crow) { true } }

          it('leaves out the fork') do
            expect(kept?(crow, fig_feat)).to be false
          end
        end

        context 'with a fork dom as the dom' do
          let(:dom) { 'fig ⑂ feat' }
          let(:roster) { super().merge(fig_roster) }

          it('keeps a row of that dom') do
            expect(kept?(crow, fig_feat)).to be true
          end
        end

        describe '#of_dom' do
          let(:preds) { [sut.of_dom('fig')] }
          let(:roster) { super().merge(fig_roster) }

          it('keeps the dom') do
            expect(kept?('otter ⑂ feat', 'fig')).to be true
          end
          it('leaves out a fork') { expect(kept?(crow, fig_feat)).to be false }
        end

        describe '#of_live' do
          let(:preds) { [sut.of_live(rows)] }
          let(:rows) { [{ 'name' => live }] }

          context 'when the dons do not call the row gone' do
            before { mock(dons).gone?(roster, 'oak', rows) { false } }

            it('keeps the row that is not gone') do
              expect(kept?(*oak)).to be true
            end
          end

          context 'when the dons do not call the fork gone' do
            before { mock(dons).gone?(roster, live, rows) { false } }

            it('keeps a live fork') { expect(kept?(live, 'pine')).to be true }
          end

          context 'when the dons call the row gone' do
            before { mock(dons).gone?(roster, sprout, rows) { true } }

            it('leaves out the row') do
              expect(kept?(sprout, 'oak')).to be false
            end
          end
        end
      end
    end
  end
end
