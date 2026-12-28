require_relative '../../spec_helper'
require_relative '../../../lib/dude/transcript/dude_registry'
require_relative '../../../lib/dude/helpers/target/move_target'
require_relative '../../../lib/dude/dudes/lists/list'
require_relative '../../../lib/dude/dudes/roster'
require_relative '../../../lib/dude/helpers/caller_local'
require_relative '../../../lib/dude/helpers/target/known_target'

OAK_SILOS = {
  'oak' => {
    'id' => 'o1', 'type' => 'core', 'dom' => 'plum', 'removed' => true
  },
  'oak ⑂ fig' => { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' }
}

module Dude
  module Transcript
    describe DudeRegistry do
      let(:silos) { OAK_SILOS }
      let(:registry) do
        DudeRegistry.new('roster.json', source:).tap(&:load)
      end
      let(:source) do
        Object.new.tap do |double|
          stub(double).read { { 'silos' => silos, 'doms' => {} } }
        end
      end
      let(:dom) { registry.parentage.dom('oak ⑂ fig') }

      it('gives a kept fork its removed parent dom') do
        expect(dom).to eq('plum')
      end
    end
  end
end

module Dude
  module Dudes
    describe Roster do
      let(:data) do
        {
          'dudes' => {
            'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' },
            'oak ⑂ fig' => {
              'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig',
              'dom' => 'plum', 'removed' => true, 'home' => 'h1'
            }
          },
          'doms' => {}
        }
      end
      let(:store) { Object.new }
      let(:sut) { described_class.new('roster.json', store: store) }
      let(:row) { data.dig('dudes', 'oak ⑂ fig') }
      let(:want) do
        {
          'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig',
          'dom' => 'fig', 'removed' => true, 'home' => 'h1'
        }
      end

      before do
        stub(store).read { data }
        mock(store).save(data)
        sut.move('dudes', 'oak ⑂ fig', 'fig')
      end

      it('moves a removed fork, keeps its fields') { expect(row).to eq(want) }
    end
  end
end

module Dude
  module Dudes
    module Lists
      describe List do
        let(:agents) { Object.new }
        let(:jobs) { Object.new }
        let(:store) { Object.new }
        let(:registry) { Object.new }
        let(:sut) do
          described_class.new(agents, store, registry, jobs, struck:)
        end
        let(:counts) { sut.counts }

        before do
          stub(jobs).call { [] }
          stub(store).load { [{ 'name' => 'plum' }] }
          stub(registry).all_doms { {} }
          stub(registry).doms { {} }
          stub(registry).load
        end

        context 'with a removed fork between a kept fork and its parent' do
          let(:roster) do
            {
              'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' },
              'oak ⑂ mid ⑂ fig' => {
                'id' => 'f1', 'parent' => 'oak ⑂ mid', 'fork' => 'fig'
              }
            }
          end
          let(:removed_rows) do
            {
              'oak ⑂ mid' => {
                'id' => 'm1', 'parent' => 'oak', 'fork' => 'mid',
                'dom' => 'plum', 'removed' => true
              }
            }
          end
          let(:struck) { true }
          let(:want) { { 'plum' => 3 } }

          before do
            stub(registry).roster { roster }
            stub(registry).known_rows { roster.merge(removed_rows) }
            stub(agents).rows { [] }
          end

          it('counts a fork under a removed fork') do
            expect(counts).to eq(want)
          end
        end

        context 'with a live kept fork under a removed parent' do
          let(:roster) do
            {
              'oak ⑂ fig' => {
                'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig'
              }
            }
          end
          let(:removed_rows) do
            {
              'oak' => {
                'id' => 'o1', 'type' => 'core', 'dom' => 'plum',
                'removed' => true
              }
            }
          end
          let(:struck) { false }
          let(:live) do
            [{ 'name' => 'oak ⑂ fig', 'state' => 'idle', 'status' => 'stale' }]
          end
          let(:want) { { 'plum' => 2 } }

          before do
            stub(registry).roster { roster }
            stub(registry).plain_roster { roster.merge(removed_rows) }
            stub(agents).rows { live }
          end

          it('counts a live fork under removed parent') do
            expect(counts).to eq(want)
          end
        end
      end
    end
  end
end

module Dude
  module Helpers
    describe CallerLocal do
      let(:registry) { Object.new }
      let(:parentage) { Object.new }
      let(:session) { Object.new }
      let(:sessions) { Object.new }
      let(:dom) { described_class.new(registry).dom }

      before do
        stub(registry).parentage { parentage }
        stub(parentage).dom('oak ⑂ fig') { 'plum' }
        stub(Local).the_session { sessions }
        stub(sessions).current { session }
        stub(session).name { 'oak ⑂ fig' }
      end

      it('gives a kept fork its removed parent dom') do
        expect(dom).to eq('plum')
      end
    end
  end
end

module Dude
  module Helpers
    module Target
      describe KnownTarget do
        let(:registry) { Object.new }
        let(:parentage) { Object.new }
        let(:row) { { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' } }
        let(:lookup) { Object.new }
        let(:sut) { described_class.new(lookup, registry.parentage) }
        let(:target) { sut.of('oak ⑂ fig', registry.roster['oak ⑂ fig']) }
        let(:pair) { [target.id, target.dom] }

        before do
          stub(registry).roster { { 'oak ⑂ fig' => row } }
          stub(registry).parentage { parentage }
          stub(parentage).dom('oak ⑂ fig') { 'plum' }
          stub(lookup).id { 'live1' }
        end

        it('gives id and dom of a kept fork') do
          expect(pair).to eq(%w[live1 plum])
        end
      end
    end
  end
end
