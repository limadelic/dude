require_relative '../lib/ship'

class Ship
  describe Ship do
    let(:sha) { 'abc123' }
    let(:host) { 'host' }
    let(:path) { 'builds.txt' }
    let(:gem) { '/x/duder-0.2.6.5.gem' }
    let(:install) { 'gem install --no-document /tmp/duder-0.2.6.5.gem' }
    let(:meta_cmd) { 'gem specification duder -v 0.2.6.5 metadata' }
    let(:said) { '0.2.6.5 is on host' }
    let(:shell) { Object.new }
    let(:builds) { Object.new }
    let(:package) { Object.new }
    let(:files) { Object.new }
    let(:sut) { Ship.new(sha, host, path) }
    let(:green) do
      [
        'gh', 'run', 'list', '-R', 'limadelic/dude', '--workflow', 'cukes.yml',
        '--commit', sha, '--event', 'push', '--limit', '1', '--json',
        'status,conclusion'
      ]
    end
    let(:runs) { '[{"status":"completed","conclusion":"success"}]' }
    let(:metadata) { sha }
    let(:shown) { "0.2.6.5\n" }
    let(:no_green) { "#{sha} has no green CI\n" }
    let(:no_answer) { "host does not answer\n" }
    let(:scp_failed) { "scp failed, exit 1\n" }
    let(:gem_failed) { "gem install failed, exit 1\n" }
    let(:proof_failed) { "dude help failed, exit 1\n" }
    let(:other_build) { "host has another build\n" }
    let(:not_shown) { "host does not show 0.2.6.5\n0.2.6.4\n" }

    before do
      stub(Shell).new(host) { shell }
      stub(Builds).new(path) { builds }
      stub(Package).new(sha, shell) { package }
      stub(Dude).files { files }
      stub(files).mktmpdir { |&folder| folder.call('/x') }
      stub(shell).run('git rev-parse', 'git', 'rev-parse', sha) { "#{sha}\n" }
      stub(shell).run('green check', *green) { runs }
      stub(shell).answers? { true }
      stub(shell).copy(gem) { nil }
      stub(shell).there('dude help', 'dude help') { '' }
      stub(shell).there('gem install', install) { '' }
      stub(shell).there('gem metadata', meta_cmd) { metadata }
      stub(shell).there('dude version', 'dude version') { shown }
      stub(builds).number(sha) { 5 }
      stub(builds).record(sha, 5) { nil }
      stub(package).build('/x', 5) { [gem, '0.2.6.5'] }
    end

    context 'when the build is proved' do
      before { mock(terminal).puts(said) }

      it('prints the version') { sut.call }
    end

    context 'when the build is recorded' do
      before do
        mock(builds).record(sha, 5)
        mock(terminal).puts(said)
      end

      it('records the sha') { sut.call }
    end

    context 'when the folder is made in a block' do
      before do
        mock(files).mktmpdir { |&f| f ? f.call('/x') : raise('no block') }
        mock(terminal).puts(said)
      end

      it('yields the folder') { sut.call }
    end

    context 'when the gem is sent' do
      before do
        mock(shell).copy(gem) { nil }
        mock(shell).there('gem install', install) { '' }
        mock(terminal).puts(said)
      end

      it('copies the gem') { sut.call }
    end

    context 'when gh is asked for the run' do
      before do
        mock(shell).run('green check', *green) { runs }
        mock(terminal).puts(said)
      end

      it('asks gh for the run') { sut.call }
    end

    context 'when the gate is closed' do
      before do
        dont_allow(package).build
        dont_allow(shell).copy(gem)
        dont_allow(shell).there('gem install', install)
        dont_allow(builds).record(sha, 5)
      end

      context 'when CI has no run' do
        let(:runs) { '[]' }

        it('stops before any build') { expect_abort(no_green) { sut.call } }
      end

      context 'when the newest run failed' do
        let(:runs) { '[{"status":"completed","conclusion":"failure"}]' }

        it('stops before any build') { expect_abort(no_green) { sut.call } }
      end

      context 'when the newest run is still running' do
        let(:runs) { '[{"status":"in_progress","conclusion":""}]' }

        it('stops before any build') { expect_abort(no_green) { sut.call } }
      end

      context 'when the host does not answer' do
        before { stub(shell).answers? { false } }

        it('stops before any build') { expect_abort(no_answer) { sut.call } }
      end
    end

    context 'when the copy fails' do
      before do
        stub(shell).copy(gem) { terminal.abort scp_failed.chomp }
        dont_allow(builds).record(sha, 5)
      end

      it('stops before the record') { expect_abort(scp_failed) { sut.call } }
    end

    context 'when the install fails' do
      before do
        stub(shell).there('gem install', install) do
          terminal.abort gem_failed.chomp
        end
        dont_allow(builds).record(sha, 5)
      end

      it('stops before the record') { expect_abort(gem_failed) { sut.call } }
    end

    context 'when the proof fails' do
      before do
        stub(shell).there('dude help', 'dude help') do
          terminal.abort proof_failed.chomp
        end
        dont_allow(builds).record(sha, 5)
      end

      it('stops before the record') { expect_abort(proof_failed) { sut.call } }
    end

    context 'when the host has another build' do
      let(:metadata) { 'other' }

      before { dont_allow(builds).record(sha, 5) }

      it('stops before the record') { expect_abort(other_build) { sut.call } }
    end

    context 'when the host does not show the version' do
      let(:shown) { "0.2.6.4\n" }

      before { dont_allow(builds).record(sha, 5) }

      before { mock(terminal).abort(not_shown) { raise SystemExit } }

      it('stops before the record') do
        expect { sut.call }.to raise_error(SystemExit)
      end
    end

    context 'when new gets a bad ref' do
      let(:rev) { ['git rev-parse', 'git', 'rev-parse', 'bad'] }

      before { dont_allow(shell).run(*rev) }

      it('asks the shell nothing') { Ship.new('bad', host, path) }
    end

    context 'when the bad ref is used' do
      let(:sut) { Ship.new('bad', host, path) }
      let(:rev) { ['git rev-parse', 'git', 'rev-parse', 'bad'] }
      let(:bad_ref) { "bad ref failed\n" }

      before { stub(shell).run(*rev) { terminal.abort bad_ref.chomp } }

      it('fails on the bad ref') { expect_abort(bad_ref) { sut.call } }
    end
  end
end
