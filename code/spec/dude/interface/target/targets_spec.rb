require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/target/targets'

module Dude
  module Interface
    module Target
      describe Targets do
        let(:sut) { described_class.new(words, registry) }
        let(:words) { %w[@ wren mv plum] }
        let(:session) { nil }
        let(:registry) { Object.new }
        let(:selection) { Object.new }
        let(:agents) { Object.new }
        let(:parked) { Object.new }
        let(:store) { Object.new }
        let(:assignment) { Object.new }
        let(:parentage) { Object.new }
        let(:doms) { { 'wren' => 'fig', 'dew' => 'fig', fork => 'fig' } }
        let(:names) { ['wren'] }
        let(:agent_rows) { [{ 'name' => 'heron', 'sessionId' => 'h1' }] }
        let(:roster) { { 'wren' => { 'id' => 'w1', 'dom' => 'fig' } } }
        let(:pair) do
          {
            'wren' => { 'id' => 'w1', 'dom' => 'fig' },
            'dew' => { 'id' => 'd1', 'dom' => 'fig' }
          }
        end
        let(:parked_rows) { {} }
        let(:fork) { 'wren ⑂ tern' }
        let(:wanted) { [Dudes::Moves::MoveTarget.new('wren', 'w1', 'fig')] }

        before do
          stub(Env).session { session }
          stub(Selection).new(words, registry) { selection }
          stub(selection).all_names.with_no_args { names }
          stub(Claude::Agents).new.with_no_args { agents }
          stub(Dudes::Sleep::Parked).new.with_no_args { parked }
          stub(parked).read.with_no_args { parked_rows }
        end

        def target(name) = sut.send(:target, name)

        def found
          sut.call
        rescue Refusal => e
          e.message
        end

        def called = found.map(&:name)

        def refused(name)
          raise_error(SystemExit, "more than one dude named #{name}")
        end

        def stub_doms
          doms.each { |name, dom| stub(parentage).dom(name) { dom } }
        end

        describe '#call' do
          before do
            stub(registry).roster.with_no_args { roster }
            stub(registry).parentage.with_no_args { parentage }
            stub(Dudes::Moves::Aside).takeover(registry, words)
            stub(agents).rows('--all') { agent_rows }
            stub(Dudes::Dom::Store).new(registry) { store }
            stub(store).load.with_no_args { [] }
            stub_doms
          end

          it('gives the name, id and dom') { expect(found).to eq(wanted) }

          context 'when a fork has no dom' do
            let(:roster) do
              {
                'wren' => { 'id' => 'w1', 'dom' => 'fig' },
                fork => { 'id' => 't1', 'parent' => 'wren' }
              }
            end

            it('gives the dom') { expect(target(fork).dom).to eq 'fig' }
          end

          context 'when the dude went on in a new session' do
            let(:agent_rows) do
              [{ 'name' => 'wren', 'sessionId' => 'w9', 'pid' => 1 }]
            end
            let(:wanted) { [Dudes::Moves::MoveTarget.new('wren', 'w9', 'fig')] }

            it('gives the id of the new session') do
              expect(found).to eq(wanted)
            end
          end

          context 'when the roster row of a dude is off' do
            let(:agent_rows) do
              [{ 'name' => 'wren', 'sessionId' => 'w9', 'state' => 'stopped' }]
            end

            it('keeps the roster session id') { expect(found).to eq(wanted) }
          end

          context 'when a stopped row has the name of a live one' do
            let(:agent_rows) do
              [
                { 'name' => 'wren', 'sessionId' => 'w0', 'state' => 'stopped' },
                { 'name' => 'wren', 'sessionId' => 'w9', 'pid' => 1 }
              ]
            end
            let(:wanted) { [Dudes::Moves::MoveTarget.new('wren', 'w9', 'fig')] }

            it('refuses nothing') { expect(found).to eq(wanted) }
          end

          context 'when the dude has no roster row' do
            let(:names) { ['heron'] }
            let(:live) { { 'name' => 'heron', 'sessionId' => 'h1' } }
            let(:stopped) do
              { 'name' => 'heron', 'sessionId' => 'h0', 'state' => 'stopped' }
            end

            before do
              stub(Dudes::Dom::Assignment).new([]) { assignment }
              stub(assignment).dom_of(live) { 'plum' }
            end

            context 'when a stopped row comes first' do
              let(:agent_rows) do
                [stopped, live]
              end
              let(:wanted) do
                [Dudes::Moves::MoveTarget.new('heron', 'h1', 'plum')]
              end

              it('skips the stopped row') { expect(found).to eq(wanted) }
            end

            context 'when the only row is stopped' do
              let(:live) { stopped }
              let(:agent_rows) { [live] }
              let(:wanted) do
                [Dudes::Moves::MoveTarget.new('heron', 'h0', 'plum')]
              end

              it('gives the only stopped session') do
                expect(found).to eq(wanted)
              end
            end

            context 'when two stopped rows have the name' do
              let(:live) { stopped }
              let(:agent_rows) do
                [live, stopped.merge('sessionId' => 'h2')]
              end
              let(:wanted) do
                [Dudes::Moves::MoveTarget.new('heron', 'h0', 'plum')]
              end

              it('gives the first stopped session') do
                expect(found).to eq(wanted)
              end
            end

            context 'when the dude of the name went aside' do
              let(:live) { { 'name' => 'heron', 'sessionId' => 'x9' } }
              let(:agent_rows) do
                [{ 'name' => 'heron1', 'sessionId' => 'd1' }, live]
              end

              it('ignores the aside row') do
                expect(found.map(&:id)).to eq(['x9'])
              end
            end

            context 'when a fork of the name is live too' do
              let(:names) { ['otter'] }
              let(:roster) { {} }
              let(:live) do
                { 'name' => 'otter', 'sessionId' => 'o9', 'pid' => 1 }
              end
              let(:agent_rows) do
                [
                  { 'name' => 'otter ⑂ fig', 'sessionId' => 'f9', 'pid' => 2 },
                  live
                ]
              end
              let(:wanted) do
                [Dudes::Moves::MoveTarget.new('otter', 'o9', 'plum')]
              end

              it('gives only the live session') { expect(found).to eq(wanted) }
            end
          end

          context 'when the roster row of a fork has no id' do
            let(:roster) do
              {
                'wren' => { 'id' => 'w1', 'dom' => 'fig' },
                fork => { 'parent' => 'wren', 'fork' => 'tern' }
              }
            end
            let(:names) { [fork] }
            let(:parked_rows) { { fork => { 'id' => 't1' } } }
            let(:wanted) { [Dudes::Moves::MoveTarget.new(fork, 't1', 'fig')] }

            it('gives the parked id of the fork') do
              expect(found).to eq(wanted)
            end
          end

          context 'when the dude is parked and not live' do
            let(:names) { ['wick'] }
            let(:parked_rows) { { 'wick' => { 'id' => 'p1', 'cwd' => '/x' } } }
            let(:wanted) { [Dudes::Moves::MoveTarget.new('wick', 'p1', nil)] }

            it('gives the parked id and no dom') { expect(found).to eq(wanted) }
          end

          context 'when the caller is in the set' do
            let(:names) { %w[wren dew] }
            let(:session) { 'w1' }
            let(:roster) { pair }

            it('puts the caller last') { expect(called).to eq(%w[dew wren]) }
          end

          context 'when the set has two dudes and no caller' do
            let(:names) { %w[wren dew] }
            let(:roster) { pair }

            it('keeps the order of words') do
              expect(called).to eq(%w[wren dew])
            end
          end

          context 'when every dude is set and the caller is one of them' do
            let(:sut) { described_class.new(words, registry, leave_out: true) }
            let(:words) { %w[all off] }
            let(:names) { %w[wren dew] }
            let(:session) { 'w1' }
            let(:roster) { pair }

            it('leaves the caller out') { expect(called).to eq(%w[dew]) }
          end

          context 'when a set is narrowed and the caller is in it' do
            let(:sut) { described_class.new(words, registry, leave_out: true) }
            let(:words) { %w[wren dew off] }
            let(:names) { %w[wren dew] }
            let(:session) { 'w1' }
            let(:roster) { pair }

            it('keeps the caller') { expect(called).to eq(%w[dew wren]) }
          end

          context 'when the set is empty' do
            let(:names) { [] }
            let(:wanted) { [] }

            it('gives an empty list') { expect(found).to eq(wanted) }
          end

          context 'when the dudes come from outside' do
            let(:sut) { described_class.new(words, registry, dudes: %w[dew]) }
            let(:roster) { pair }

            it('takes the names as given, not from the words') do
              expect(called).to eq(%w[dew])
            end
          end

          context 'when the dudes come from outside in two doms' do
            let(:sut) do
              described_class.new(words, registry, dudes: %w[wren dew])
            end
            let(:session) { 'w1' }
            let(:roster) do
              {
                'wren' => { 'id' => 'w1', 'dom' => 'fig' },
                'dew' => { 'id' => 'd1', 'dom' => 'plum' }
              }
            end

            it('keeps the caller last') { expect(called).to eq(%w[dew wren]) }
          end

          context 'when two live rows have the name of a roster row' do
            let(:roster) { { 'wren' => { 'id' => 'w9', 'dom' => 'fig' } } }
            let(:agent_rows) do
              [
                { 'name' => 'wren', 'sessionId' => 'w8', 'pid' => 1 },
                { 'name' => 'wren', 'sessionId' => 'w9', 'pid' => 2 }
              ]
            end

            it('picks the live roster id') do
              expect(target('wren').id).to eq 'w9'
            end
          end

          context 'when a dead row has the name of a roster row' do
            let(:agent_rows) { [{ 'name' => 'wren', 'sessionId' => 'w9' }] }

            it('ignores the dead row') { expect(target('wren').id).to eq 'w1' }
          end

          context 'when the dude went on after /clear' do
            let(:agent_rows) do
              [{ 'name' => 'wren', 'sessionId' => 'w5', 'pid' => 7 }]
            end

            it('takes the new live id') { expect(target('wren').id).to eq 'w5' }
          end

          context 'when a fork with no id in its roster row is live' do
            let(:roster) { { fork => { 'fork' => 'tern' } } }
            let(:doms) { { fork => nil } }
            let(:agent_rows) do
              [{ 'name' => fork, 'sessionId' => 'k9', 'pid' => 3 }]
            end

            it('gives the live id of the fork') do
              expect(target(fork).id).to eq 'k9'
            end
          end

          context 'when the live session of a roster row has no session id' do
            let(:agent_rows) { [{ 'name' => 'wren', 'sessionId' => nil }] }

            it('gives the roster id, nil session') do
              expect(found).to eq(wanted)
            end
          end
        end

        describe 'refusal' do
          before do
            stub(agents).rows('--all') { agent_rows }
            dont_allow(Dudes::Moves::Aside).takeover(registry, words)
          end

          context 'when two running sessions have the name of a roster row' do
            let(:agent_rows) do
              [
                { 'name' => 'wren', 'sessionId' => 'w9', 'state' => 'idle' },
                { 'name' => 'wren', 'sessionId' => 'w8', 'state' => 'idle' }
              ]
            end

            it('refuses two running rows') do
              expect { sut.call }.to refused('wren')
            end
          end

          context 'when the second name has two running sessions' do
            let(:names) { %w[wren dew] }
            let(:roster) { pair }
            let(:agent_rows) do
              [
                { 'name' => 'dew', 'sessionId' => 'd8', 'state' => 'idle' },
                { 'name' => 'dew', 'sessionId' => 'd9', 'state' => 'idle' }
              ]
            end

            it('refuses the second name') do
              expect { sut.call }.to refused('dew')
            end
          end
        end

        describe 'reads' do
          before do
            stub(registry).roster.with_no_args { roster }
            stub(registry).parentage.with_no_args { parentage }
            stub_doms
            stub(Dudes::Moves::Aside).takeover(registry, words)
          end

          context 'when the dude has a roster row' do
            before { mock(agents).rows('--all') { agent_rows } }

            it('reads the agents once') { found }
          end

          context 'when the dude is live with no roster row' do
            let(:names) { ['heron'] }
            let(:wanted) do
              [Dudes::Moves::MoveTarget.new('heron', 'h1', 'plum')]
            end

            before do
              stub(Dudes::Dom::Store).new(registry) { store }
              stub(store).load.with_no_args { [] }
              mock(agents).rows('--all') { agent_rows }.ordered
              mock(Dudes::Dom::Assignment).new([]) { assignment }.ordered
              mock(assignment).dom_of(agent_rows.first) { 'plum' }.ordered
            end

            it('reads in order and gives the dom') do
              expect(found).to eq(wanted)
            end
          end
        end

        describe 'takeover' do
          let(:off) { described_class.new(words, registry, takeover: false) }

          context 'when takeover is on' do
            before do
              mock(agents).rows('--all') { agent_rows }.ordered
              mock(Dudes::Moves::Aside).takeover(registry, words).ordered
              mock(registry).roster.with_no_args { roster }.ordered
              stub(registry).parentage.with_no_args { parentage }
              stub_doms
            end

            it('sets aside after the refusal, before the pick') { found }
          end

          context 'when takeover is off' do
            before do
              stub(agents).rows('--all') { agent_rows }
              stub(registry).roster.with_no_args { roster }
              stub(registry).parentage.with_no_args { parentage }
              stub_doms
              dont_allow(Dudes::Moves::Aside).takeover
            end

            it('sets nothing aside') { off.call }
          end
        end
      end
    end
  end
end
