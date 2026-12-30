require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/list'
require_relative '../../../../lib/dude/dudes/sleep/parked'
require_relative '../../../../lib/dude/dudes/lists/session_colors'

module Dude
  module Dudes
    module Lists
      describe List do
        let(:sut) do
          described_class.new(
            agents, store, registry, jobs, struck: struck, assignment: places
          )
        end
        let(:struck) { false }
        let(:places) { Object.new }
        let(:names) { sut.blocks(**query).flat_map(&:last).map(&:first) }
        let(:query) { {} }
        let(:alpha_rows) { "🐶 alpha\n  alpha.one\n  alpha.one ⑂ fork" }
        let(:gamma_row) { "❔ no dom\n  \e[1mgamma\e[0m" }
        let(:agents) { Object.new }
        let(:store) { Object.new }
        let(:registry) { Object.new }
        let(:jobs) { Object.new }
        let(:assignment) { Object.new }
        let(:don) { Object.new }
        let(:don_name) { nil }
        let(:marks) { {} }
        let(:all_doms) { marks }
        let(:removed) { [] }
        let(:removed_rows) { {} }
        let(:job_list) { [] }
        let(:parked) { Object.new }
        let(:parked_rows) { {} }
        let(:doms) do
          [
            { 'name' => 'beta', 'label' => '~/dom/beta🎳' },
            { 'name' => 'alpha', 'label' => '~/dom/alpha🐶' },
            { 'name' => 'delta', 'label' => '~/dom/delta🌊' }
          ]
        end
        let(:roster) do
          {
            'alpha.one' => { 'dom' => 'alpha', 'type' => 'core' },
            'beta.two' => { 'dom' => 'beta', 'type' => 'core' },
            'alpha.one ⑂ fork' => {
              'dom' => 'alpha', 'parent' => 'alpha.one', 'fork' => 'fork'
            }
          }
        end
        let(:dom_of) do
          {
            'beta.one' => 'beta',
            'delta.one' => 'delta',
            'alpha.one' => 'alpha',
            'alpha.one ⑂ fork' => 'alpha',
            'alpha ⑂ x' => 'alpha',
            'beta ⑂ y' => 'beta',
            'gamma' => nil
          }
        end
        let(:live) do
          [
            { 'name' => 'alpha.one', 'state' => 'idle' },
            { 'name' => 'alpha.one ⑂ fork', 'state' => 'busy' },
            { 'name' => 'beta.one', 'state' => 'waiting', 'pid' => 4010 },
            { 'name' => 'beta ⑂ y', 'state' => 'idle', 'pid' => 4011 },
            { 'name' => 'gamma', 'state' => 'idle', 'pid' => 4012 }
          ]
        end

        before do
          stub(registry).roster.with_no_args { roster }
          stub(registry).doms.with_no_args { marks }
          stub(registry).all_doms.with_no_args { all_doms }
          stub(registry).removed.with_no_args { removed }
          stub(registry).known_rows.with_no_args { roster.merge(removed_rows) }
          stub(registry).removed_rows.with_no_args { removed_rows }
          stub(registry).plain_roster.with_no_args do
            roster.merge(removed_rows.reject { |_, row| row['fork'] })
          end
          stub(Sleep::Parked).new.with_no_args { parked }
          stub(parked).read.with_no_args { parked_rows }
          stub(store).load.with_no_args { doms }
          mock(jobs).call.with_no_args { job_list }
          mock(agents).rows('--all') { live }
          stub(places).call(doms) { assignment }
          stub(assignment).dom_of { |row| dom_of[row['name']] }
          stub(Dom::Store).new(registry) { store }
          doms.each { |dom| stub(store).path_of(dom) { '/fixture/zoo' } }
          stub(Dom::Don).new('/fixture/zoo') { don }
          stub(don).name.with_no_args { don_name }
        end

        describe '#blocks' do
          let(:alpha) do
            [
              ['alpha.one', '  alpha.one'],
              ['alpha.one ⑂ fork', '  alpha.one ⑂ fork']
            ]
          end
          let(:gamma) { ['gamma', "  \e[1mgamma\e[0m", nil] }
          let(:head) { ['🐶 alpha', alpha] }
          let(:tail) { ['❔ no dom', [gamma]] }

          it('gives each dom heading') { expect(sut.blocks.first).to eq(head) }
          it('gives no dom rows last') { expect(sut.blocks.last).to eq(tail) }
        end

        describe '#call' do
          let(:otters) { sut.call.split("\n").grep(/otter/) }
          let(:struck_otter) { "  \e[2;9motter\e[0m" }
          let(:pair) { ['  otter', struck_otter] }
          let(:text) { sut.call }
          let(:rows) { text.split("\n") }
          let(:alpha_one) { '  alpha.one' }
          let(:beta_two) { '  beta.two' }
          let(:struck_two) { "  \e[2;9mbeta.two\e[0m" }
          let(:bold_one) { "  \e[1mbeta.one\e[0m" }

          context 'when a roster dude is live' do
            it('prints its name plain') { expect(rows).to include(alpha_one) }
          end

          context 'when a roster dude is not live' do
            let(:live) { [{ 'name' => 'gamma', 'state' => 'idle' }] }

            it('strikes beta') { expect(rows).to include(struck_two) }
          end

          context 'when a roster dude is off and not live' do
            let(:live) { [{ 'name' => 'gamma', 'state' => 'idle' }] }
            let(:parked_rows) do
              { 'beta.two' => { 'id' => 'b2', 'cwd' => '/b' } }
            end

            it('prints its name plain') { expect(rows).to include(beta_two) }
          end

          context 'when a live dude is not in the roster and maps to a dom' do
            it('shows it bold') { expect(rows).to include(bold_one) }
          end

          context 'when the roster holds a dude with no dom' do
            let(:roster) do
              {
                'finch' => {
                  'type' => 'solo',
                  'home' => '/fixture/loon/.claude/silos/finch'
                },
                'alpha.one' => { 'dom' => 'alpha', 'type' => 'core' }
              }
            end
            let(:live) { [] }
            let(:shown) do
              "🐶 alpha\n  \e[2;9malpha.one\e[0m\n❔ no dom\n  \e[2;9mfinch\e[0m"
            end

            it('prints it last') { expect(sut.call).to eq(shown) }
          end

          context 'when the dom of a roster dude is not there' do
            let(:doms) { [{ 'name' => 'plum', 'label' => '~/dom/plum🦚' }] }
            let(:roster) do
              {
                'finch' => {
                  'type' => 'solo', 'dom' => 'ghost',
                  'home' => '/fixture/loon/.claude/silos/finch'
                },
                'otter' => { 'type' => 'solo', 'dom' => 'plum' }
              }
            end
            let(:live) { [] }
            let(:shown) do
              "🦚 plum\n  \e[2;9motter\e[0m\n❔ no dom\n  \e[2;9mfinch\e[0m"
            end

            describe '#call', 'prints known dom, then no dom' do
              it { expect(sut.call).to eq(shown) }
            end
          end

          context 'when a removed dude is live and has no roster row' do
            let(:removed) { ['otter'] }
            let(:live) { [{ 'name' => 'otter', 'state' => 'idle' }] }
            let(:dom_of) { { 'otter' => 'alpha' } }

            it('does not print it') { expect(text).not_to include('otter') }
          end

          context 'when a removed dude is live in its own session' do
            let(:removed) { ['otter'] }
            let(:live) do
              [{ 'name' => 'otter', 'sessionId' => 'own', 'state' => 'idle' }]
            end
            let(:dom_of) { { 'otter' => 'alpha' } }
            let(:removed_rows) do
              {
                'otter' => {
                  'id' => 'own', 'dom' => 'alpha', 'removed' => true
                }
              }
            end

            let(:once) { [struck_otter] }

            it('prints it once, struck') { expect(otters).to eq(once) }
          end

          context 'when a removed dude name is live in another session' do
            let(:removed) { ['otter'] }
            let(:live) do
              [{ 'name' => 'otter', 'sessionId' => 'other', 'state' => 'idle' }]
            end
            let(:dom_of) { { 'otter' => 'alpha' } }
            let(:removed_rows) do
              {
                'otter' => {
                  'id' => 'own', 'dom' => 'alpha', 'removed' => true
                }
              }
            end

            describe '#otters', 'prints other session' do
              it { expect(otters).to contain_exactly(*pair) }
            end
          end

          context(
            'when a removed dude is live in its own session and another'
          ) do
            let(:removed) { ['otter'] }
            let(:live) do
              [
                { 'name' => 'otter', 'sessionId' => 'own', 'state' => 'idle' },
                { 'name' => 'otter', 'sessionId' => 'other', 'state' => 'idle' }
              ]
            end
            let(:dom_of) { { 'otter' => 'alpha' } }
            let(:removed_rows) do
              {
                'otter' => {
                  'id' => 'own', 'dom' => 'alpha', 'removed' => true
                }
              }
            end

            describe '#otters', 'prints other session' do
              it { expect(otters).to contain_exactly(*pair) }
            end
          end

          context 'when the roster has more than one dom' do
            it('prints the first dom') { expect(rows.first).to eq('🐶 alpha') }
          end

          context 'when a dom has a live dude' do
            let(:wanted) do
              [
                '🐶 alpha', '  alpha.one', '  alpha.one ⑂ fork', '🎳 beta',
                "  \e[1mbeta ⑂ y\e[0m", "  \e[1mbeta.one\e[0m",
                "  \e[2;9mbeta.two\e[0m", '❔ no dom', "  \e[1mgamma\e[0m"
              ].join("\n")
            end

            it('prints the whole listing') { expect(text).to eq(wanted) }
          end

          context 'when a new live dude has the name of a dom' do
            let(:sut) { described_class.new(agents, store, registry, jobs) }
            let(:live) { [{ 'name' => 'delta.new', 'pid' => 4013 }] }

            let(:tail) { "🌊 delta\n  \e[1mdelta.new\e[0m" }

            it('prints it under its dom') { expect(text).to end_with(tail) }

            let(:fork_one) { 'alpha.one ⑂ fork' }

            it('drops gone fork') { expect(text).not_to include(fork_one) }
          end

          context 'when a live dude maps to a dom the roster does not list' do
            let(:live) do
              [
                { 'name' => 'delta.one', 'state' => 'idle', 'pid' => 4013 }
              ]
            end

            let(:tail) { "🌊 delta\n  \e[1mdelta.one\e[0m" }

            it('prints that dom last') { expect(text).to end_with(tail) }
          end

          context 'when the roster holds a dom with only a gone fork' do
            let(:roster) do
              super().merge(
                'echo ⑂ x' => {
                  'dom' => 'echo', 'parent' => 'echo', 'fork' => 'x'
                }
              )
            end

            let(:echo) { "  \e[2;9mecho ⑂ x\e[0m" }

            it('drops the gone fork') { expect(rows).not_to include(echo) }

            context 'when struck' do
              let(:struck) { true }
              let(:forks) { sut.call(forks: true) }

              it('shows it in forks') { expect(forks).to include(echo) }
              it('keeps cores') { expect(rows).to include(struck_two) }
            end
          end

          context 'when a gone fork is first in the roster' do
            let(:live) { [] }
            let(:roster) do
              {
                'delta ⑂ x' => {
                  'dom' => 'delta', 'parent' => 'delta', 'fork' => 'x'
                },
                'beta.two' => { 'dom' => 'beta', 'type' => 'core' },
                'delta.k' => { 'dom' => 'delta', 'type' => 'core' }
              }
            end

            let(:heads) { sut.blocks.map(&:first) }
            let(:two_doms) { ['🎳 beta', '🌊 delta'] }

            it('doms in roster order') { expect(heads).to eq(two_doms) }
          end

          context 'when the roster holds a live fork' do
            let(:fork_row) { '  alpha.one ⑂ fork' }

            it('prints it plain') { expect(rows).to include(fork_row) }
          end

          context 'when a live fork is not in the roster' do
            let(:bold_fork) { "  \e[1mbeta ⑂ y\e[0m" }

            it('prints it bold') { expect(rows).to include(bold_fork) }
          end

          context 'when a live fork has its parent in the dom' do
            let(:live) do
              [
                { 'name' => 'alpha ⑂ x', 'state' => 'idle', 'pid' => 4014 },
                { 'name' => 'alpha', 'state' => 'idle' }
              ]
            end
            let(:roster) do
              { 'alpha' => { 'dom' => 'alpha', 'type' => 'core' } }
            end

            let(:two_names) { ['alpha', 'alpha ⑂ x'] }

            it('fork after parent') { expect(names).to eq(two_names) }
          end

          context 'when a roster dom is a fork listed before its parent' do
            let(:doms) do
              [
                { 'name' => 'fig ⑂ feat', 'label' => '~/dom/fig ⑂ feat' },
                { 'name' => 'fig', 'label' => '🔴 fig' }
              ]
            end
            let(:roster) do
              {
                'fig.one' => { 'dom' => 'fig ⑂ feat', 'type' => 'core' },
                'fig.two' => { 'dom' => 'fig', 'type' => 'core' }
              }
            end
            let(:live) do
              [
                { 'name' => 'fig.one', 'state' => 'idle' },
                { 'name' => 'fig.two', 'state' => 'idle' }
              ]
            end
            let(:rows) { "🔴 fig\n  fig.two\nfig ⑂ feat\n  fig.one" }

            it('fork after its parent, with rows') { expect(text).to eq(rows) }
          end

          context 'when the CLAUDE.md of a dom names a don' do
            let(:don_name) { 'yak' }
            let(:doms) { [{ 'name' => 'zoo', 'label' => '~/dom/zoo🦁' }] }
            let(:roster) do
              {
                'ant.a' => { 'dom' => 'zoo', 'type' => 'core' },
                'yak.k' => { 'dom' => 'zoo', 'type' => 'core' }
              }
            end
            let(:live) { [] }

            let(:don_first) { ['yak.k', 'ant.a'] }

            it('prints the don first') { expect(names).to eq(don_first) }
          end

          context 'when a gone fork sits between two live rows' do
            let(:roster) do
              {
                'b ⑂ z' => { 'dom' => 'alpha', 'parent' => 'b', 'fork' => 'z' }
              }
            end
            let(:live) do
              [
                { 'name' => 'b.c', 'state' => 'idle', 'pid' => 4015 },
                { 'name' => 'b', 'state' => 'idle', 'pid' => 4016 }
              ]
            end
            let(:dom_of) { super().merge('b' => 'alpha', 'b.c' => 'alpha') }

            let(:bc_pair) { ['b', 'b.c'] }

            it('prints only the two live rows') { expect(names).to eq(bc_pair) }
          end
        end

        describe 'with the solo type' do
          let(:lines) { sut.call('solo').split("\n") }
          let(:roster) do
            super().merge(
              'alpha.solo' => { 'dom' => 'alpha', 'type' => 'solo' }
            )
          end
          let(:dom_of) { super().merge('alpha.solo' => 'alpha') }

          let(:struck_two) { "  \e[2;9mbeta.two\e[0m" }
          let(:bold_one) { "  \e[1mbeta.one\e[0m" }

          it('drops a core') { expect(lines).not_to include('  alpha.one') }
          it('drops a struck core') { expect(lines).not_to include(struck_two) }
          it('drops a stranger') { expect(lines).not_to include(bold_one) }

          context 'when a dom has no rows left' do
            let(:live) { [{ 'name' => 'alpha.one', 'state' => 'idle' }] }

            it('prints no header') { expect(lines).not_to include('🎳 beta') }
          end

          context 'when a roster solo is live' do
            let(:live) { [{ 'name' => 'alpha.solo', 'state' => 'idle' }] }
            let(:alpha_solo) { '  alpha.solo' }

            it('prints its name plain') { expect(lines).to include(alpha_solo) }
          end

          context 'when a roster solo is not live' do
            let(:struck_solo) { "  \e[2;9malpha.solo\e[0m" }

            it('shows it struck') { expect(lines).to include(struck_solo) }
          end
        end

        describe 'with a solo row that has no home and no dom' do
          let(:roster) { { 'wren' => { 'id' => 'w1', 'type' => 'solo' } } }
          let(:dom_of) { { 'wren' => nil } }
          let(:live) { [] }

          let(:lines) { sut.call.split("\n") }
          let(:struck_wren) { "  \e[2;9mwren\e[0m" }

          it('shows it struck') { expect(lines).to include(struck_wren) }

          context 'when it is off' do
            let(:parked_rows) { { 'wren' => { 'id' => 'w1', 'cwd' => '/w' } } }

            it('prints its name plain') { expect(lines).to include('  wren') }
          end

          context 'when it is removed' do
            let(:roster) do
              {
                'wren' => {
                  'id' => 'w1', 'type' => 'solo', 'removed' => true
                }
              }
            end
            let(:removed_rows) { roster }

            it('shows it struck') { expect(lines).to include(struck_wren) }
          end
        end

        describe 'with no dom, one list by name' do
          let(:doms) { [] }
          let(:roster) { {} }
          let(:dom_of) { { 'dude' => nil, 'dude1' => nil, 'dude2' => nil } }
          let(:lines) { sut.call.split("\n") }

          context 'when a live dude has no row and a removed dude1 is there' do
            let(:live) do
              [{ 'name' => 'dude', 'state' => 'idle', 'pid' => 4017 }]
            end
            let(:removed_rows) do
              {
                'dude1' => {
                  'id' => 'd1', 'type' => 'solo', 'removed' => true
                }
              }
            end

            let(:pair) { ["  \e[1mdude\e[0m", "  \e[2;9mdude1\e[0m"] }

            it('prints dude, then struck dude1') { expect(lines).to eq(pair) }
          end

          context 'when a removed dude1 is there and a live dude2 has no row' do
            let(:live) do
              [{ 'name' => 'dude2', 'state' => 'idle', 'pid' => 4018 }]
            end
            let(:removed_rows) do
              {
                'dude1' => {
                  'id' => 'd1', 'type' => 'solo', 'removed' => true
                }
              }
            end

            let(:pair) { ["  \e[2;9mdude1\e[0m", "  \e[1mdude2\e[0m"] }

            it('prints dude1 first, then dude2') { expect(lines).to eq(pair) }
          end

          context 'when two live dudes with no row come in the wrong order' do
            let(:live) do
              [
                { 'name' => 'zed', 'state' => 'idle', 'pid' => 4019 },
                { 'name' => 'amy', 'state' => 'idle', 'pid' => 4020 }
              ]
            end
            let(:dom_of) { { 'zed' => nil, 'amy' => nil } }

            let(:pair) { ["  \e[1mamy\e[0m", "  \e[1mzed\e[0m"] }

            it('prints them by name') { expect(lines).to eq(pair) }
          end
        end

        describe 'with the forks filter' do
          let(:lines) { sut.call(forks: true).split("\n") }
          let(:fork_row) { '  alpha.one ⑂ fork' }
          let(:bold_fork) { "  \e[1mbeta ⑂ y\e[0m" }
          let(:bold_one) { "  \e[1mbeta.one\e[0m" }
          let(:alpha_one) { '  alpha.one' }

          it('keeps the live fork') { expect(lines).to include(fork_row) }
          it('drops bold') { expect(lines).not_to include(bold_fork) }
          it('drops untyped') { expect(lines).not_to include(bold_one) }
          it('drops a roster core') { expect(lines).not_to include(alpha_one) }

          context 'when a roster fork is not live' do
            let(:live) { [] }
            let(:gone) { "  \e[2;9malpha.one ⑂ fork\e[0m" }

            it('drops the gone fork') { expect(lines).not_to include(gone) }
          end
        end

        describe 'with the core type' do
          let(:lines) { sut.call('core').split("\n") }

          it('keeps the live core') { expect(lines).to include('  alpha.one') }
          describe '#lines', 'keeps core' do
            it { expect(lines).to include("  \e[2;9mbeta.two\e[0m") }
          end
          describe '#lines', 'drops untyped' do
            it { expect(lines).not_to include("  \e[1mbeta.one\e[0m") }
          end
          describe '#lines', 'keeps fork of core' do
            it { expect(lines).to include('  alpha.one ⑂ fork') }
          end
          describe '#lines', 'drops bold' do
            it { expect(lines).not_to include("  \e[1mbeta ⑂ y\e[0m") }
          end
        end

        describe 'with forks of a type' do
          let(:roster) do
            super().merge(
              'beta.idol' => { 'dom' => 'beta', 'type' => 'idol' },
              'beta.idol ⑂ kid' => {
                'dom' => 'beta', 'parent' => 'beta.idol', 'fork' => 'kid'
              }
            )
          end
          let(:dom_of) { super().merge('beta.idol ⑂ kid' => 'beta') }
          let(:live) do
            super() + [{ 'name' => 'beta.idol ⑂ kid', 'state' => 'idle' }]
          end

          context 'with that type' do
            let(:query) { { type: 'idol', forks: true } }

            it('keeps its forks') { expect(names).to eq(['beta.idol ⑂ kid']) }
          end

          let(:core) { sut.call('core', forks: true) }
          let(:idol) { sut.call('idol').split("\n") }

          describe '#core', 'drops other forks' do
            it { expect(core).not_to include('beta.idol ⑂ kid') }
          end
          describe '#idol', 'lists by parent type' do
            it { expect(idol).to include('  beta.idol ⑂ kid') }
          end
        end

        describe 'with a name' do
          let(:roster) do
            super().merge(
              'beta.kent' => { 'dom' => 'beta', 'type' => 'idol' },
              'beta.kent ⑂ kid' => {
                'dom' => 'beta', 'parent' => 'beta.kent', 'fork' => 'kid'
              },
              'beta.dash' => { 'dom' => 'beta', 'type' => 'idol' },
              'beta.dash ⑂ spark' => {
                'dom' => 'beta', 'parent' => 'beta.dash', 'fork' => 'spark'
              },
              'beta.kentucky' => { 'dom' => 'beta', 'type' => 'idol' }
            )
          end
          let(:dom_of) do
            super().merge(
              'beta.kent ⑂ kid' => 'beta', 'beta.dash ⑂ spark' => 'beta'
            )
          end
          let(:live) do
            super() + [
              { 'name' => 'beta.kent', 'state' => 'idle' },
              { 'name' => 'beta.kent ⑂ kid', 'state' => 'idle' },
              { 'name' => 'beta.dash', 'state' => 'idle' },
              { 'name' => 'beta.dash ⑂ spark', 'state' => 'idle' },
              { 'name' => 'beta.kentucky', 'state' => 'idle' }
            ]
          end

          let(:listed) { sut.call('idol', named: 'kent') }
          let(:kent_idol) { "🎳 beta\n  beta.kent" }

          it('keeps idol with role') { expect(listed).to eq(kent_idol) }

          context 'with forks and the role of the parent' do
            let(:query) { { type: 'idol', forks: true, named: 'kent' } }

            it('keeps its forks') { expect(names).to eq(['beta.kent ⑂ kid']) }
          end

          context 'with forks and the full name of the parent' do
            let(:query) { { type: 'idol', forks: true, named: 'beta.dash' } }

            it('keeps its forks') { expect(names).to eq(['beta.dash ⑂ spark']) }
          end
        end

        describe 'with a dom' do
          let(:beta) do
            [
              '🎳 beta', "  \e[1mbeta ⑂ y\e[0m", "  \e[1mbeta.one\e[0m",
              "  \e[2;9mbeta.two\e[0m"
            ]
          end
          let(:two) { ['beta.two', "  \e[2;9mbeta.two\e[0m"] }

          let(:alpha_text) { sut.call(dom: 'alpha') }
          let(:beta_text) { sut.call(dom: 'beta') }
          let(:beta_lines) { beta_text.split("\n") }
          let(:filtered) { sut.blocks('core', dom: 'beta') }
          let(:bold_one) { "  \e[1mbeta.one\e[0m" }

          it('keeps that dom') { expect(alpha_text).to eq(alpha_rows) }
          describe '#filtered', 'filters dom by type' do
            it { expect(filtered).to eq([['🎳 beta', [two]]]) }
          end
          it('keeps the untyped dude bold') { expect(beta_lines).to eq(beta) }
          it('keeps a live dude') { expect(beta_text).to include(bold_one) }
          describe '#alpha_text', 'drops a stray dude' do
            it { expect(alpha_text).not_to include('beta.one') }
          end
          describe '#beta_text', 'drops a dude with no dom' do
            it { expect(beta_text).not_to include('gamma') }
          end

          context 'when the roster holds a gone fork of each dom' do
            let(:roster) do
              super().merge(
                'alpha ⑂ gone' => {
                  'dom' => 'alpha', 'parent' => 'alpha', 'fork' => 'gone'
                },
                'beta ⑂ gone' => {
                  'dom' => 'beta', 'parent' => 'beta', 'fork' => 'gone'
                }
              )
            end
            let(:struck) { true }
            let(:forks) { sut.call(forks: true, dom: 'alpha') }

            let(:gone_fork) { "  \e[2;9malpha ⑂ gone\e[0m" }
            let(:other) { 'beta ⑂ gone' }

            it('keeps the gone fork') { expect(forks).to include(gone_fork) }
            it('drops the other dom') { expect(forks).not_to include(other) }
          end
        end

        describe 'with a dom and a fork of it' do
          let(:doms) do
            [
              { 'name' => 'fig ⑂ feat', 'label' => '~/dom/fig ⑂ feat' },
              { 'name' => 'fig', 'label' => '🔴 fig' }
            ]
          end
          let(:roster) do
            {
              'otter ⑂ feat' => {
                'dom' => 'fig', 'parent' => 'otter', 'fork' => 'feat'
              },
              'reed ⑂ feat' => {
                'dom' => 'fig ⑂ feat', 'parent' => 'reed', 'fork' => 'feat'
              }
            }
          end
          let(:live) do
            [
              { 'name' => 'otter ⑂ feat', 'state' => 'idle' },
              { 'name' => 'reed ⑂ feat', 'state' => 'idle' },
              { 'name' => 'gamma', 'state' => 'idle' }
            ]
          end
          let(:rows) { "🔴 fig\n  otter ⑂ feat\nfig ⑂ feat\n  reed ⑂ feat" }

          let(:feat) { sut.call(dom: 'fig', groups: ['feat']) }
          let(:glob) { sut.call(dom: 'fig', groups: ['fe*']) }
          let(:bare) { sut.call(dom: 'fig') }
          let(:minus) { sut.call(dom: 'fig', minus: [{ groups: ['feat'] }]) }
          let(:alone) { "🔴 fig\n  otter ⑂ feat" }

          it('prints each row under its dom') { expect(feat).to eq(rows) }
          it('takes a glob for the fork') { expect(glob).to eq(rows) }
          it('keeps the dom alone') { expect(bare).to eq(alone) }
          it('does not widen dom to forks') { expect(minus).to eq('') }
        end

        describe 'session colors' do
          let(:doms) { [{ 'name' => 'rec', 'label' => '~/dom/rec🎳' }] }
          let(:roster) do
            {
              'rec.one' => { 'dom' => 'rec', 'id' => 'sid-old' },
              'rec.gone' => { 'dom' => 'rec', 'id' => 'sid-gone' }
            }
          end
          let(:dom_of) { { 'rec.new' => 'rec' } }
          let(:live) do
            [
              { 'name' => 'rec.one', 'sessionId' => 'sid-one', 'pid' => 4002 },
              { 'name' => 'rec.new', 'sessionId' => 'sid-new', 'pid' => 4003 }
            ]
          end
          let(:job_list) do
            [
              { color: 'green', sessionId: 'sid-one' },
              { color: 'purple', sessionId: 'sid-gone' },
              { color: 'cyan', sessionId: 'sid-new' }
            ]
          end
          let(:lines) { sut.call.split("\n") }

          let(:prefix) { "  \e[38;2;0;0;0;" }
          let(:one) do
            "#{prefix}#{SessionColors::BACKGROUNDS['green']}mrec.one\e[0m"
          end
          let(:gone) do
            "#{prefix}#{SessionColors::BACKGROUNDS['purple']}m" \
            "\e[2;9mrec.gone\e[0m"
          end
          let(:fresh) do
            "#{prefix}#{SessionColors::BACKGROUNDS['cyan']}m\e[1mrec.new\e[0m"
          end

          it('paints a live row') { expect(lines).to include(one) }
          it('strikes a gone row') { expect(lines).to include(gone) }
          it('paints a new row bold') { expect(lines).to include(fresh) }
        end

        describe 'with a glob' do
          let(:gam) { sut.call(globs: ['gam*']) }
          let(:zz) { sut.call(globs: ['zz*']) }
          let(:core_alpha) { sut.call('core', globs: ['alpha*']) }
          let(:idol_alpha) { sut.call('idol', globs: ['alpha*']) }

          it('keeps the live rows that match') { expect(gam).to eq(gamma_row) }
          it('gives nothing when no match') { expect(zz).to eq('') }
          describe '#core_alpha', 'keeps core rows that match' do
            it { expect(core_alpha).to eq(alpha_rows) }
          end
          it('leaves out other type rows') { expect(idol_alpha).to eq('') }
        end

        describe 'with a dude name' do
          let(:fork_row) { "🐶 alpha\n  alpha.one ⑂ fork" }
          let(:named) { sut.call(dudes: ['gamma']) }
          let(:forked) { sut.call(dudes: ['alpha.one ⑂ fork']) }

          describe '#named', 'keeps only the row with that name' do
            it { expect(named).to eq(gamma_row) }
          end
          describe '#forked', 'keeps only the fork by full name' do
            it { expect(forked).to eq(fork_row) }
          end
        end

        describe 'with sets' do
          let(:gamma) { 'gamma' }
          let(:sets) { sut.call(sets: [[gamma]]) }

          it('keeps a live dude off roster') { expect(sets).to include(gamma) }
          it('drops a roster dude') { expect(sets).not_to include('alpha.one') }
        end

        describe 'with minus filters' do
          let(:doms) do
            [
              { 'name' => 'oak', 'label' => '~/dom/oak🌳' },
              { 'name' => 'pine', 'label' => '~/dom/pine🌲' }
            ]
          end
          let(:roster) do
            {
              'oak.kent' => { 'dom' => 'oak', 'type' => 'idol' },
              'oak.kent ⑂ fern' => {
                'dom' => 'oak', 'parent' => 'oak.kent', 'fork' => 'fern'
              },
              'oak.wren' => { 'dom' => 'oak', 'type' => 'core' },
              'oak.wren ⑂ gone' => {
                'dom' => 'oak', 'parent' => 'oak.wren', 'fork' => 'gone'
              },
              'oak.raw' => { 'dom' => 'oak' },
              'pine.moth' => { 'dom' => 'pine', 'type' => 'idol' }
            }
          end
          let(:dom_of) do
            {
              'oak.kent' => 'oak', 'oak.kent ⑂ fern' => 'oak',
              'oak.wren' => 'oak',
              'oak.raw' => 'oak', 'pine.moth' => 'pine', 'drift' => 'oak'
            }
          end
          let(:live) do
            [
              { 'name' => 'oak.kent', 'state' => 'idle' },
              { 'name' => 'oak.kent ⑂ fern', 'state' => 'idle' },
              { 'name' => 'oak.wren', 'state' => 'idle' },
              { 'name' => 'oak.raw', 'state' => 'idle' },
              { 'name' => 'pine.moth', 'state' => 'idle' },
              { 'name' => 'drift', 'state' => 'idle' }
            ]
          end

          context 'with an idol' do
            let(:query) { { type: 'idol' } }
            let(:kept) { ['oak.kent', 'oak.kent ⑂ fern', 'pine.moth'] }

            it('keeps the idols and their forks') { expect(names).to eq(kept) }
          end

          context 'without an idol' do
            let(:query) { { minus: [{ type: 'idol' }] } }

            let(:kept) { ['oak.raw', 'oak.wren', 'drift'] }

            it('drops idols, keeps untyped') { expect(names).to eq(kept) }
          end

          context 'with forks' do
            let(:query) { { forks: true } }

            it('keeps the forks') { expect(names).to eq(['oak.kent ⑂ fern']) }
          end

          context 'without forks' do
            let(:query) { { minus: [{ forks: true }] } }
            let(:kept) do
              ['oak.kent', 'oak.raw', 'oak.wren', 'drift', 'pine.moth']
            end

            it('keeps the dude a fork hangs from') { expect(names).to eq(kept) }
          end

          context 'with a dom' do
            let(:query) { { dom: 'oak' } }
            let(:kept) do
              ['oak.kent', 'oak.kent ⑂ fern', 'oak.raw', 'oak.wren', 'drift']
            end

            it('keeps the rows of the dom') { expect(names).to eq(kept) }
          end

          context 'without a dom' do
            let(:query) { { minus: [{ dom: 'oak' }] } }

            it('leaves out its rows') { expect(names).to eq(['pine.moth']) }
          end

          context 'with a named idol' do
            let(:query) { { type: 'idol', named: 'kent' } }

            it('keeps only that idol') { expect(names).to eq(['oak.kent']) }
          end

          context 'without a named idol' do
            let(:query) { { minus: [{ type: 'idol', named: 'kent' }] } }
            let(:kept) do
              ['oak.kent ⑂ fern', 'oak.raw', 'oak.wren', 'drift', 'pine.moth']
            end

            it('leaves out only that idol') { expect(names).to eq(kept) }
          end

          context 'without a dom and an idol' do
            let(:query) { { minus: [{ dom: 'oak' }, { type: 'idol' }] } }

            it('leaves out the rows of both') { expect(names).to eq([]) }
          end
        end

        describe 'with a child dom whose parent dom is left out' do
          let(:doms) do
            super() + [{ 'name' => 'alpha ⑂ x', 'label' => '~/dom/alpha ⑂ x' }]
          end
          let(:roster) do
            super().merge(
              'beta.solo' => { 'dom' => 'beta', 'type' => 'solo' },
              'x.solo' => { 'dom' => 'alpha ⑂ x', 'type' => 'solo' }
            )
          end
          let(:live) do
            super() + [
              { 'name' => 'beta.solo', 'state' => 'idle' },
              { 'name' => 'x.solo', 'state' => 'idle' }
            ]
          end
          let(:solo_names) { sut.blocks('solo').flat_map(&:last).map(&:first) }
          let(:solo) { ['beta.solo', 'x.solo'] }

          describe '#solo_names', 'keeps the child dom in roster order' do
            it { expect(solo_names).to eq(solo) }
          end
        end

        describe 'with a roster dude that has no dom' do
          let(:roster) { super().merge('finch' => { 'type' => 'core' }) }
          let(:last_head) { sut.blocks('core').last.first }

          it('lists it under no dom') { expect(last_head).to eq('❔ no dom') }
        end

        describe '#counts' do
          let(:totals) { { 'beta' => 3, 'alpha' => 2, 'delta' => 0 } }

          it('counts the gone cores too') { expect(sut.counts).to eq(totals) }

          context 'when a fork is gone and a removed dude is live' do
            let(:roster) { super().merge('beta ⑂ gone' => gone) }
            let(:gone) do
              { 'dom' => 'beta', 'parent' => 'beta', 'fork' => 'gone' }
            end
            let(:removed) { ['otter'] }
            let(:live) { super() + [{ 'name' => 'otter' }] }
            let(:dom_of) { super().merge('otter' => 'beta') }
            let(:sizes) { sut.counts.values_at('alpha', 'beta') }

            describe '#sizes', 'counts two alpha and three beta rows' do
              it { expect(sizes).to eq([2, 3]) }
            end
          end

          context 'when the parentage comes from outside' do
            let(:sut) do
              described_class.new(
                agents, store, registry, jobs,
                parentage: family, assignment: places
              )
            end
            let(:family) { Object.new }
            let(:parentage) { Object.new }

            before do
              mock(family).call(roster) { parentage }
              stub(parentage).dom { |name| roster.dig(name, 'dom') }
              roster.each_key { |name| stub(parentage).fork?(name) { false } }
            end

            it('parentage built once') { expect(sut.counts).to eq(totals) }
          end

          context 'when a roster fork is gone' do
            let(:live) { [{ 'name' => 'alpha.one', 'state' => 'idle' }] }

            it('does not count it') { expect(sut.counts['alpha']).to eq(1) }
          end

          context 'when a removed dude is live' do
            let(:removed) { ['otter'] }
            let(:roster) { {} }
            let(:doms) { [{ 'name' => 'plum', 'label' => '~/dom/plum🍑' }] }
            let(:live) { [{ 'name' => 'otter', 'state' => 'idle' }] }
            let(:dom_of) { { 'otter' => 'plum' } }

            it('does not count it') { expect(sut.counts).to eq('plum' => 0) }
          end
        end

        describe '#dons' do
          let(:alpha_don) { "🐶 \e[2;9malpha\e[0m" }
          let(:minus) { sut.dons('alpha', minus: [{ dom: 'alpha' }]) }
          let(:alpha_dons) { sut.dons('alpha') }
          let(:beta_dons) { sut.dons('beta') }

          it('prints only that dom') { expect(alpha_dons).to eq(alpha_don) }
          it('drops the don a minus takes') { expect(minus).to eq('') }

          context 'when the don is a live fork' do
            let(:marks) { { 'alpha' => { 'don' => 'alpha.one ⑂ fork' } } }
            let(:others) { "🎳 \e[2;9mbeta\e[0m\n🌊 \e[2;9mdelta\e[0m" }

            let(:shown) { sut.dons(minus: [{ forks: true }]) }

            it('drops the fork don') { expect(shown).to eq(others) }
          end

          context 'when the roster marks another dude as the don' do
            let(:marks) { { 'beta' => { 'don' => 'beta.two' } } }

            let(:marked) { "🎳 \e[2;9mbeta.two\e[0m" }

            it('prints the marked dude') { expect(beta_dons).to eq(marked) }
          end

          context 'when the don has a session color' do
            let(:live) do
              [{ 'name' => 'beta', 'sessionId' => 's1', 'pid' => 4001 }]
            end
            let(:job_list) { [{ color: 'green', sessionId: 's1' }] }

            let(:green) do
              "🎳 \e[38;2;0;0;0;#{SessionColors::BACKGROUNDS['green']}mbeta\e[0m"
            end

            it('prints it on its color') { expect(beta_dons).to eq(green) }
          end
        end

        describe 'a restored fork' do
          let(:doms) { [{ 'name' => 'plum', 'label' => '~/dom/plum🦚' }] }
          let(:roster) do
            {
              'oak' => { 'dom' => 'plum', 'type' => 'core' },
              'oak ⑂ fig' => {
                'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig'
              }
            }
          end
          let(:live) do
            [
              {
                'name' => 'oak ⑂ fig', 'state' => 'idle', 'pid' => 4013,
                'sessionId' => 'f1'
              }
            ]
          end
          let(:struck) { true }
          let(:listed) { sut.call(forks: true) }
          let(:shown) { "🦚 plum\n  oak ⑂ fig" }

          it('lists it live') { expect(listed).to eq(shown) }

          context 'when the fork is removed' do
            let(:roster) do
              {
                'oak' => { 'dom' => 'plum', 'type' => 'core' },
                'oak ⑂ fig' => {
                  'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig',
                  'removed' => true
                }
              }
            end
            let(:shown) { "🦚 plum\n  \e[2;9moak ⑂ fig\e[0m" }

            it('strikes the fork row') { expect(listed).to eq(shown) }
          end
        end

        describe 'removed dudes' do
          let(:removed) { ['otter', 'heron ⑂ kit'] }
          let(:kit) { 'heron ⑂ kit' }
          let(:rows) { sut.call.split("\n") }
          let(:plain_text) do
            [
              '🐶 alpha', '  alpha.one', '  alpha.one ⑂ fork',
              "  \e[2;9motter\e[0m",
              '🎳 beta', "  \e[1mbeta ⑂ y\e[0m", "  \e[1mbeta.one\e[0m",
              "  \e[2;9mbeta.two\e[0m", '❔ no dom', "  \e[1mgamma\e[0m"
            ].join("\n")
          end
          let(:removed_rows) do
            {
              'otter' => { 'id' => 'o1', 'dom' => 'alpha', 'removed' => true },
              'heron ⑂ kit' => {
                'dom' => 'alpha', 'parent' => 'heron', 'fork' => 'kit',
                'removed' => true
              }
            }
          end

          context 'when struck' do
            let(:struck) { true }
            let(:struck_text) do
              [
                '🐶 alpha', '  alpha.one', '  alpha.one ⑂ fork',
                "  \e[2;9m#{kit}\e[0m", "  \e[2;9motter\e[0m", '🎳 beta',
                "  \e[1mbeta ⑂ y\e[0m", "  \e[1mbeta.one\e[0m",
                "  \e[2;9mbeta.two\e[0m", '❔ no dom', "  \e[1mgamma\e[0m"
              ].join("\n")
            end
            let(:fork_text) do
              [
                '🐶 alpha', '  alpha.one ⑂ fork', "  \e[2;9m#{kit}\e[0m"
              ].join("\n")
            end

            let(:listed) { sut.call }

            it('strikes the removed dude') { expect(listed).to eq(struck_text) }
            let(:forks) { sut.call(forks: true) }

            it('strikes the removed fork') { expect(forks).to eq(fork_text) }

            context 'when the removed fork has no dom of its own' do
              let(:removed_rows) do
                {
                  'heron' => {
                    'id' => 'h1', 'dom' => 'alpha', 'removed' => true
                  },
                  'heron ⑂ kit' => {
                    'parent' => 'heron', 'fork' => 'kit', 'removed' => true
                  }
                }
              end

              let(:dom_forks) { sut.call(forks: true, dom: 'alpha') }
              let(:shown) do
                "🐶 alpha\n  alpha.one ⑂ fork\n  \e[2;9m#{kit}\e[0m"
              end

              it('shows it under its parent') { expect(dom_forks).to eq(shown) }
            end

            context 'when the dom of the removed fork is unknown' do
              let(:removed_rows) do
                {
                  'heron ⑂ kit' => {
                    'dom' => 'ghost', 'parent' => 'heron', 'fork' => 'kit',
                    'removed' => true
                  }
                }
              end

              let(:listed) { sut.call(forks: true) }
              let(:shown) do
                "🐶 alpha\n  alpha.one ⑂ fork\n❔ no dom\n  \e[2;9m#{kit}\e[0m"
              end

              it('shows it under no dom') { expect(listed).to eq(shown) }
            end
          end

          it('strikes it in plain') { expect(sut.call).to eq(plain_text) }

          context 'when the dom of a removed dude is removed' do
            let(:all_doms) { { 'gull' => { 'label' => '~/dom/gull🐦' } } }
            let(:removed_rows) do
              { 'kite' => { 'id' => 'k1', 'dom' => 'gull', 'removed' => true } }
            end
            let(:struck_kite) { "  \e[2;9mkite\e[0m" }

            it('prints the dom label') { expect(rows).to include('🐦 gull') }
            it('prints it struck') { expect(rows).to include(struck_kite) }
          end

          let(:forked) { 'heron ⑂ kit' }

          it('leaves out the fork') { expect(sut.call).not_to include(forked) }

          context 'when the removed dude is live' do
            let(:live) do
              [{ 'name' => 'otter', 'state' => 'idle', 'sessionId' => 's1' }]
            end

            let(:struck_otter) { "  \e[2;9motter\e[0m" }

            context 'when struck' do
              let(:struck) { true }

              it('live row struck') { expect(rows).to include(struck_otter) }
            end

            it('strikes the otter') { expect(rows).to include(struck_otter) }
          end
        end
      end
    end
  end
end
