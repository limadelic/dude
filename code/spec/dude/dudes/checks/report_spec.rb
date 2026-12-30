require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/checks/report'

module Dude
  module Dudes
    module Checks
      describe Report do
        let(:sut) { described_class.new(name, roster) }
        let(:lines) { sut.call }
        let(:state) { lines.first }
        let(:local) { lines[1] }
        let(:eli_out) { lines[2] }
        let(:index) { lines.last }
        let(:name) { 'nag' }
        let(:roster) { {} }
        let(:agents) { Object.new }
        let(:resolver) { Object.new }
        let(:parked) { Object.new }
        let(:eli) { Object.new }
        let(:eli_argv) { Object.new }
        let(:rows) { [row] }
        let(:row) do
          {
            'name' => name, 'sessionId' => 'sid', 'cwd' => '/fixture/nag',
            'state' => 'working', 'pid' => 4242
          }
        end
        let(:other) { { 'name' => 'other', 'state' => 'idle', 'pid' => 1 } }
        let(:home) { '/fixture/home' }
        let(:home_claude) { '/fixture/home/.claude' }
        let(:path) { '/fixture/nag/CLAUDE.local.md' }
        let(:parent_local) { '/fixture/benito/CLAUDE.local.md' }
        let(:exists) { true }
        let(:parent) { nil }
        let(:key) { nil }
        let(:parked_rows) { {} }
        let(:argv) { %W[local #{path}] }
        let(:eli_text) { 'ok eli' }
        let(:ok_state) { 'ok state: working pid 4242' }
        let(:ok_local) { 'ok local: /fixture/nag/CLAUDE.local.md' }
        let(:missing) { 'bad local: /fixture/nag/CLAUDE.local.md (missing)' }
        let(:no_local) { 'no local: a session at ~ has no local by rule' }

        before do
          stub(Env).home { home }
          stub(Claude::Agents).new { agents }
          mock(agents).rows('--all') { rows }
          stub(Local::Resolver).new { resolver }
          stub(resolver).path { path }
          stub(resolver).parent { parent }
          stub(resolver).indexed_key(parent) { key }
          stub(Files).exist?(anything) { false }
          stub(Files).exist?(path) { exists }
          stub(Sleep::Parked).new { parked }
          stub(parked).read { parked_rows }
          stub(EliArgv).new(roster) { eli_argv }
          stub(eli_argv).call(name, path) { argv }
          stub(Eli).new(argv) { eli }
          stub(eli).call { eli_text }
        end

        describe 'state' do
          it('shows state') { expect(state).to eq ok_state }

          context 'when the rows hold other names' do
            let(:rows) { [other, row] }

            it('shows the named row') { expect(state).to eq ok_state }
          end

          context 'when another row name only contains the name' do
            let(:rows) { [row.merge('name' => 'nag-old', 'pid' => 5), row] }

            it('counts only the exact name') { expect(state).to eq ok_state }
          end

          context 'when the row has a status and no state' do
            let(:row) do
              {
                'name' => name,
                'status' => 'blocked',
                'pid' => 4242
              }
            end

            it('shows status') do
              expect(state).to eq 'ok state: blocked pid 4242'
            end
          end

          context 'when two sessions have the name' do
            let(:rows) { [row, row.merge('pid' => 5)] }
            let(:bad_pids) { 'bad state: 2 sessions named nag (pids 4242, 5)' }

            it('is bad with both pids') { expect(state).to eq bad_pids }

            it('is not ok with two sessions') { expect(sut.ok?).to be false }
          end

          context 'when no session has the name' do
            let(:rows) { [] }

            context 'when the parked store has no row for it' do
              let(:bad_session) { 'bad state: no session named nag' }

              it('is bad with no session') { expect(state).to eq bad_session }
            end

            context 'when the parked store has a row for it' do
              let(:parked_rows) { { 'nag' => { 'id' => 'n1', 'cwd' => '/x' } } }

              it('shows off') { expect(state).to eq 'ok state: off' }
            end
          end

          context 'when the row names the resolver input' do
            before do
              mock(Local::Resolver).new(
                { 'session_id' => 'sid', 'cwd' => '/fixture/nag' },
                home_claude
              ) { resolver }
            end

            it('gives the resolver the row and home') do
              expect(state).to eq ok_state
            end
          end

          context 'when the row has no cwd' do
            let(:row) do
              {
                'name' => name, 'sessionId' => 'sid', 'state' => 'working',
                'pid' => 4242
              }
            end

            before do
              mock(Local::Resolver).new(
                { 'session_id' => 'sid', 'cwd' => nil },
                home_claude
              ) { resolver }
            end

            it('gives the resolver no cwd') { expect(state).to eq ok_state }
          end

          context 'when the row has no session id' do
            let(:row) do
              {
                'name' => name, 'cwd' => '/fixture/nag', 'state' => 'working',
                'pid' => 4242
              }
            end

            before do
              mock(Local::Resolver).new(
                { 'session_id' => nil, 'cwd' => '/fixture/nag' },
                home_claude
              ) { resolver }
            end

            it('gives the resolver no session id') do
              expect(state).to eq ok_state
            end
          end

          context 'when another name has no session' do
            let(:name) { 'otter' }
            let(:rows) { [] }
            let(:bad_otter) { 'bad state: no session named otter' }

            it('names the session') { expect(state).to eq bad_otter }
          end
        end

        describe 'local' do
          it('shows the local path') { expect(local).to eq ok_local }

          context 'when the local is missing' do
            let(:exists) { false }

            it('shows the path as missing') { expect(local).to eq missing }
          end

          context 'when the resolver has no path' do
            let(:path) { nil }

            it('shows none') { expect(local).to eq 'bad local: none' }
          end

          context 'when the local is the home CLAUDE.local.md' do
            let(:path) { '/fixture/home/CLAUDE.local.md' }

            it('shows no local at home') { expect(local).to eq no_local }
          end

          context 'when the home file has an x suffix' do
            let(:path) { '/fixture/home/CLAUDE.local.x.md' }

            it('shows no local for an x suffix') do
              expect(local).to eq no_local
            end
          end

          context 'when the home file has an x suffix and is not stat' do
            let(:path) { '/fixture/home/CLAUDE.local.x.md' }

            before { dont_allow(Files).exist?(path) }

            it('does not stat the x suffix file') { sut.call }
          end

          context 'when the home file has a bak suffix' do
            let(:path) { '/fixture/home/CLAUDE.local.md.bak' }
            let(:exists) { false }
            let(:bak_missing) { "bad local: #{path} (missing)" }

            it('shows the bak file as missing') do
              expect(local).to eq bak_missing
            end
          end

          context 'when the local is in a subdir' do
            let(:path) { '/fixture/home/nag/CLAUDE.local.md' }
            let(:exists) { false }
            let(:sub_missing) { "bad local: #{path} (missing)" }

            it('shows the subdir as missing') do
              expect(local).to eq sub_missing
            end
          end
        end

        describe 'eli' do
          it('shows ok when eli is clean') { expect(eli_out).to eq 'ok eli' }

          context 'when the dude is a solo' do
            let(:roster) { { 'nag' => { 'dom' => 'nag', 'type' => 'solo' } } }
            let(:argv) { %W[local gig /fixture/nag/CLAUDE.local.md] }

            before { mock(Eli).new(argv) { eli } }

            it('shows the eli of the solo argv') do
              expect(eli_out).to eq 'ok eli'
            end
          end

          context 'when eli finds a hit' do
            let(:eli_text) do
              "/fixture/nag/CLAUDE.local.md:3 rule-x bad line\n"
            end

            it('shows the eli hit lines') { expect(eli_out).to eq eli_text }

            it('is not ok on an eli hit') { expect(sut.ok?).to be false }
          end

          context 'when eli is bad' do
            let(:eli_text) { 'bad eli: not found' }

            it('is not ok when eli is bad') { expect(sut.ok?).to be false }
          end

          context 'when eli says okay without a space' do
            let(:eli_text) { 'okay eli' }

            it('is not ok on an okay line') { expect(sut.ok?).to be false }
          end

          context 'when the local is missing' do
            let(:exists) { false }

            it('has no eli line when missing') { expect(lines.size).to eq 2 }

            context 'when eli is not run' do
              before { dont_allow(Eli).new(anything) }

              it('does not run eli when missing') { sut.call }
            end
          end

          context 'when the session is at home' do
            let(:path) { '/fixture/home/CLAUDE.local.md' }

            before { dont_allow(Eli).new(anything) }

            it('has no eli line at home') { expect(lines.size).to eq 2 }
          end
        end

        describe 'index' do
          context 'when the name is not a fork' do
            it('has no index line') { expect(lines.size).to eq 3 }
          end

          context 'when the name is a fork' do
            let(:name) { 'rec.benito ⑂ fandango' }
            let(:parent) { '/fixture/benito' }
            let(:key) { 'rec.benito ⑂ fandango' }
            let(:ok_index) { "ok index: #{parent_local}:3" }

            before { stub(resolver).line(key, parent) { 3 } }

            it('shows the fork row line') { expect(index).to eq ok_index }

            context 'when the parent local has no row for the fork' do
              let(:key) { nil }
              let(:no_row) { "bad index: no row in #{parent_local}" }

              it('is bad with no row') { expect(index).to eq no_row }
            end

            context 'when the fork has no parent' do
              let(:parent) { nil }
              let(:no_parent) { 'bad index: no row in none' }

              it('is bad with no parent') { expect(index).to eq no_parent }
            end
          end
        end

        describe '#ok?' do
          it('is true when all ok') { expect(sut.ok?).to be true }

          context 'when the session is missing' do
            let(:rows) { [] }

            it('is false with no session') { expect(sut.ok?).to be false }
          end

          context 'when two lines are bad' do
            let(:rows) { [] }
            let(:path) { nil }

            it('is false with two bad lines') { expect(sut.ok?).to be false }
          end

          context 'when the session is at home' do
            let(:path) { '/fixture/home/CLAUDE.local.md' }

            it('is true at home') { expect(sut.ok?).to be true }
          end

          context 'when the local is missing' do
            let(:exists) { false }

            it('is false when local is missing') { expect(sut.ok?).to be false }
          end
        end
      end
    end
  end
end
