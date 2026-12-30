require_relative '../../../../lib/dude/env'
require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/wake'
require_relative '../../../../lib/dude/claude/transcript/record'
require_relative '../../../../lib/dude/claude/job/find'
require_relative '../../../../lib/dude/dom/jobs/move'

module Dude
  module Dudes
    module Sleep
      describe Wake do
        let(:failed) { Claude::Failure::Failed }
        Move = Dom::Jobs::Move

        let(:sut) do
          described_class.new(name, session, folder, parked, registry)
        end
        let(:name) { 'robin' }
        let(:rows) { {} }
        let(:parked) do
          Object.new.tap do |file|
            stub(file).read { rows }
            stub(file).forget
          end
        end
        let(:home) { '/fixture/home/robin' }
        let(:known) { { 'robin' => { 'home' => home } } }
        let(:registry) do
          Object.new.tap { |roster| stub(roster).known_rows { known } }
        end
        let(:fig_registry) do
          Object.new.tap do |roster|
            stub(roster).known_rows { known }
            stub(roster).doms { { 'fig' => { 'path' => folder } } }
          end
        end
        let(:bin) { '/fixture/bin/dude' }
        let(:disk) { ["#{home}/CLAUDE.md"] }
        let(:settings) do
          hook = {
            'type' => 'command',
            'command' => "#{bin} home_file #{home}/CLAUDE.md"
          }
          JSON.generate(
            'hooks' => { 'SessionStart' => [{ 'hooks' => [hook] }] }
          )
        end
        let(:skip) { '--dangerously-skip-permissions' }
        let(:session) { '1f23195b-1111-4222-8333-444455556666' }
        let(:folder) { '/fixture/dom/fig' }
        let(:job) { '1a2b3c4d' }
        let(:cwd) { '/fixture/dom/robin' }
        let(:row) do
          {
            'name' => 'robin', 'sessionId' => session, 'id' => job,
            'cwd' => cwd, 'pid' => 4242
          }
        end
        let(:live) { [] }
        let(:all) { [] }
        let(:unset) do
          { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }
        end
        let(:start) do
          [unset, 'claude', '--bg', '--name', name, '--resume', session]
        end
        let(:ok) { true }
        let(:status) { Object.new.tap { |done| stub(done).success? { ok } } }
        let(:listed) { Object.new.tap { |done| stub(done).success? { true } } }
        let(:out) { "backgrounded · #{job} · robin\n" }
        let(:err) { '' }
        let(:gone) { [] }
        let(:exists) { true }
        let(:transcript) do
          Object.new.tap { |file| stub(file).exist? { exists } }
        end
        let(:no_job) { Object.new.tap { |found| stub(found).call { nil } } }
        let(:sorter) { Object.new.tap { |sort| stub(sort).call } }

        before do
          stub(Claude::Transcript::Record).new(session) { transcript }
          stub(Files).directory? { |path| !gone.include?(path) }
          stub(Env).bin { bin }
          stub(Shell).capture2('claude', 'agents', '--json') do
            [JSON.generate(live), listed]
          end
          stub(Shell).capture2('claude', 'agents', '--all', '--json') do
            [JSON.generate(all), listed]
          end
          stub(Shell).capture3 { [out, err, status] }
          stub(Files).file? { |path| disk.include?(path) }
          stub(Claude::Job::Find).new(anything, anything) { no_job }
          stub(Claude::Job::Find).session(anything) { nil }
          stub(Dom::Jobs::Sort).new(anything) { sorter }
        end

        context 'when the session is live' do
          let(:live) { [row] }

          before { dont_allow(Shell).capture3 }

          it('does nothing') { sut.call }
        end

        context 'when the session is live with no parked row' do
          let(:live) { [row] }

          before { mock(parked).forget('robin') }

          it('forgets the parked row and returns false') do
            expect(sut.call).to be false
          end
        end

        context 'when the session is live and its parked row has keys' do
          let(:live) { [row] }
          let(:parked_row) do
            { 'id' => '5e6f7a8b', 'color' => 'green', 'job' => '5e6f7a8b' }
          end
          let(:rows) { { 'robin' => parked_row } }
          let(:keep) { Object.new }

          before do
            stub(Env).home { '/fixture' }
            stub(Files).exist?(
              '/fixture/.claude/jobs/1a2b3c4d/state.json'
            ) { true }
            mock(Run::Keep)
              .new('/fixture/.claude/jobs/1a2b3c4d/state.json') { keep }
            mock(keep).restore(parked_row)
            mock(parked).forget('robin')
          end

          it('restores the keys into the live job, then forgets the row') do
            expect(sut.call).to be false
          end
        end

        context(
          'when the session is live and its parked job has a tmp folder'
        ) do
          let(:live) { [row] }
          let(:parked_row) { { 'id' => '5e6f7a8b', 'job' => '7f1a2b30' } }
          let(:rows) { { 'robin' => parked_row } }
          let(:keep) { Object.new }
          let(:scratch) { Object.new }

          before do
            stub(Env).home { '/fixture' }
            stub(Files).exist?(
              '/fixture/.claude/jobs/1a2b3c4d/state.json'
            ) { true }
            stub(Run::Keep).new(anything) { keep }
            stub(keep).restore
            mock(Scratch).new('7f1a2b30') { scratch }
            mock(scratch).restore('1a2b3c4d')
          end

          it('moves the tmp folder of the parked job into the live job') do
            sut.call
          end
        end

        context 'when the session is not live and has no folder' do
          let(:folder) { nil }

          before { dont_allow(Shell).capture3 }

          it('raises that there is no folder and runs nothing') do
            expect { sut.call }.to raise_error(failed, 'no folder')
          end
        end

        context 'when the folder is gone' do
          let(:gone) { [folder] }
          let(:text) { "no folder #{folder}" }

          before { dont_allow(Shell).capture3 }

          it('raises that the folder is gone and runs nothing') do
            expect { sut.call }.to raise_error(Claude::Failure::Failed, text)
          end
        end

        context 'when the session has no transcript' do
          let(:exists) { false }
          let(:text) { 'robin has no session to bring back' }

          before { dont_allow(Shell).capture3 }

          it('raises that the dude has no session to bring back') do
            expect { sut.call }.to raise_error(Claude::Failure::Failed, text)
          end
        end

        context 'when the job folder of a stopped session is gone' do
          let(:all) { [row] }
          let(:gone) { [cwd] }
          let(:text) { "no folder #{cwd}" }

          before { dont_allow(Shell).capture3 }

          it('raises that the job folder is gone and runs nothing') do
            expect { sut.call }.to raise_error(Claude::Failure::Failed, text)
          end
        end

        context 'when a dead dude has respawnFlags' do
          let(:all) { [row.except('pid')] }

          before { mock(Claude::Cli).start('respawn', job, chdir: cwd) }

          it('respawns the job once') { expect(sut.call).to eq(job) }
        end

        context 'when an old job of the same name is beside the own session' do
          let(:old) do
            {
              'name' => 'robin', 'sessionId' => 'a0ld0000-1111',
              'id' => 'a0ld0000',
              'cwd' => '/fixture/old', 'state' => 'stopped'
            }
          end
          let(:all) { [old, row.except('pid')] }

          before { mock(Claude::Cli).start('respawn', job, chdir: cwd) }

          it('respawns the own job id, not the old job') do
            expect(sut.call).to eq(job)
          end
        end

        context 'when a stopped session with a job has no transcript' do
          let(:all) { [row] }
          let(:exists) { false }

          before do
            mock(Shell).capture3(
              unset, 'claude', 'respawn', job, chdir: cwd
            ) { [out, err, status] }
          end

          it('respawns it anyway') { sut.call }
        end

        context 'when the folder starts with a tilde' do
          let(:folder) { '~/plum' }

          before do
            mock(Shell).capture3(
              *start, '--settings', settings,
              chdir: File.expand_path('~/plum')
            ) { [out, err, status] }
          end

          it('resumes the session in the expanded folder') { sut.call }
        end

        context 'when a fork of the same name comes first in the roster' do
          let(:name) { 'walter' }
          let(:home) { '/fixture/home/walter' }
          let(:known) do
            {
              'walter ⑂ dew' => { 'parent' => 'walter', 'fork' => 'dew' },
              'walter' => { 'home' => home }
            }
          end

          before do
            mock(Shell).capture3(
              *start, '--settings', settings, chdir: folder
            ) { [out, err, status] }
          end

          it('resumes walter with his name and his own settings') { sut.call }
        end

        context 'when the fork of a dude comes back' do
          let(:name) { 'walter ⑂ dew' }
          let(:known) do
            {
              'walter ⑂ dew' => { 'parent' => 'walter', 'fork' => 'dew' },
              'walter' => { 'home' => '/fixture/home/walter' }
            }
          end

          before do
            mock(Shell).capture3(*start, chdir: folder) { [out, err, status] }
          end

          it('resumes the fork under its full name with no settings') do
            sut.call
          end
        end

        context 'when a removed dude comes back' do
          let(:name) { 'dude2' }
          let(:home) { '/fixture/home/dude2' }
          let(:known) { { 'dude2' => { 'home' => home } } }

          before do
            mock(Shell).capture3(
              *start, '--settings', settings, chdir: folder
            ) { [out, err, status] }
          end

          it('resumes it under the name dude2') { sut.call }
        end

        context 'when the session is stopped with a job' do
          let(:all) { [row] }

          before do
            mock(Shell).capture3(
              unset, 'claude', 'respawn', job, chdir: cwd
            ) { [out, err, status] }
          end

          it('respawns the job in its own folder and returns the job id') do
            expect(sut.call).to eq(job)
          end
        end

        context 'when a stopped dude of a dom comes back' do
          let(:all) { [row] }
          let(:known) { { 'robin' => { 'home' => home, 'dom' => 'fig' } } }
          let(:registry) { fig_registry }

          let(:mover) { Object.new.tap { |move| stub(move).call } }

          before do
            mock(Move).new('fig', name, place: folder, job: job) { mover }
            mock(Claude::Cli).start('respawn', job, chdir: folder)
          end

          it('moves the job to the dom folder and respawns it') do
            expect(sut.call).to eq(job)
          end
        end

        context 'when the move of a stopped dude finds no transcript' do
          let(:all) { [row] }
          let(:known) { { 'robin' => { 'home' => home, 'dom' => 'fig' } } }
          let(:registry) { fig_registry }
          let(:text) { "no transcript for #{job}" }
          let(:error) { Claude::Failure::Failed }
          let(:mover) { Object.new }

          before do
            stub(Move).new('fig', name, place: folder, job: job) { mover }
            stub(mover).call { raise Dom::Unknown, text }
            dont_allow(Shell).capture3
          end

          it('fails it') { expect { sut.call }.to raise_error(error, text) }
        end

        context 'when a stopped dude of a dom is in its dom folder' do
          let(:all) { [row] }
          let(:cwd) { folder }
          let(:known) { { 'robin' => { 'home' => home, 'dom' => 'fig' } } }
          let(:registry) { fig_registry }

          before do
            dont_allow(Move).new
            mock(Claude::Cli).start('respawn', job, chdir: folder)
          end

          it('respawns it with no move') { expect(sut.call).to eq(job) }
        end

        context 'when a stopped dude of a removed dom comes back' do
          let(:all) { [row] }
          let(:known) { { 'robin' => { 'home' => home, 'dom' => 'fig' } } }
          let(:registry) do
            Object.new.tap do |roster|
              stub(roster).known_rows { known }
              stub(roster).doms { {} }
            end
          end

          before { mock(Claude::Cli).start('respawn', job, chdir: cwd) }

          it('respawns it in its own folder') { expect(sut.call).to eq(job) }
        end

        context 'when a dude of a dom resumes with no parked row' do
          let(:known) { { 'robin' => { 'home' => home, 'dom' => 'fig' } } }
          let(:registry) do
            Object.new.tap do |roster|
              stub(roster).known_rows { known }
              stub(roster).doms { { 'fig' => { 'path' => folder } } }
            end
          end

          before { dont_allow(Move).new }

          it('moves nothing before the dude is live') do
            expect(sut.call).to eq(job)
          end
        end

        context 'when a parked dude of a dom comes back' do
          let(:rows) { { 'robin' => { 'id' => session, 'cwd' => cwd } } }
          let(:known) { { 'robin' => { 'home' => home, 'dom' => 'fig' } } }
          let(:registry) do
            Object.new.tap do |roster|
              stub(roster).known_rows { known }
              stub(roster).doms { { 'fig' => { 'path' => folder } } }
            end
          end

          before { dont_allow(Move).new }

          it('moves nothing before the dude is live') do
            expect(sut.call).to eq(job)
          end
        end

        context 'when a dude with no dom resumes' do
          before { dont_allow(Move).new }

          it('moves nothing') { expect(sut.call).to eq(job) }
        end

        context 'when the session is not live and resumes' do
          it('returns the job id that claude printed') do
            expect(sut.call).to eq(job)
          end
        end

        context 'when claude prints no job id on resume' do
          let(:out) { "no job\n" }
          let(:text) { 'claude gave no job id' }

          it('raises that claude gave no job id') do
            expect { sut.call }.to raise_error(Claude::Failure::Failed, text)
          end
        end

        context 'when two stopped jobs share the name' do
          let(:all) do
            [
              {
                'name' => name, 'id' => 'aaaa1111',
                'sessionId' => 'aaaa1111-x'
              },
              {
                'name' => name, 'id' => 'bbbb2222',
                'sessionId' => 'bbbb2222-x'
              }
            ]
          end

          let(:message) { 'robin has 2 sessions: aaaa1111, bbbb2222' }

          before { dont_allow(Shell).capture3 }

          it('raises the ids of both and runs nothing') do
            expect { sut.call }.to raise_error(Claude::Failure::Failed, message)
          end
        end

        context 'when the stopped session has no job' do
          let(:all) { [row.except('id')] }

          before do
            mock(Shell).capture3(
              *start, '--settings', settings, chdir: folder
            ) { [out, err, status] }
          end

          it('resumes the session in the folder') { sut.call }
        end

        context 'when the session is not known' do
          before do
            mock(Shell).capture3(
              *start, '--settings', settings, chdir: folder
            ) { [out, err, status] }
          end

          it('resumes the session in the folder') { sut.call }
        end

        context 'when the roster has no home for the dude' do
          let(:known) { {} }

          before do
            mock(Shell).capture3(*start, chdir: folder) { [out, err, status] }
          end

          it('resumes the session with no settings and no skip flag') do
            sut.call
          end
        end

        context 'when the home has no files on disk' do
          let(:disk) { [] }

          before do
            mock(Shell).capture3(*start, chdir: folder) { [out, err, status] }
          end

          it('resumes the session with no settings and no skip flag') do
            sut.call
          end
        end

        context 'when the parked row has the settings and no skip flag' do
          let(:parked_row) do
            { 'id' => session, 'flags' => ['--settings', settings] }
          end
          let(:rows) { { 'robin' => parked_row } }

          before do
            mock(Shell).capture3(
              *start, '--settings', settings, chdir: folder
            ) { [out, err, status] }
          end

          it('resumes the parked job with its saved flags and no skip flag') do
            sut.call
          end
        end

        context 'when the parked row has the skip flag' do
          let(:parked_row) do
            { 'id' => session, 'flags' => ['--settings', settings, skip] }
          end
          let(:rows) { { 'robin' => parked_row } }

          before do
            mock(Shell).capture3(
              *start, '--settings', settings, skip, chdir: folder
            ) { [out, err, status] }
          end

          it('resumes the parked job with its saved skip flag once') do
            sut.call
          end
        end

        context 'when the job of the session has the skip flag' do
          let(:job_path) { '/fixture/jobs/1a2b3c4d/state.json' }

          before do
            stub(Claude::Job::Find).session(session) { job_path }
            stub(Files).read(job_path) do
              JSON.generate('respawnFlags' => [skip])
            end
            mock(Shell).capture3(
              *start, '--settings', settings, skip, chdir: folder
            ) { [out, err, status] }
          end

          it('resumes with the settings and the skip flag once') { sut.call }
        end

        context 'when only the transcript says bypass' do
          let(:jsonl) { '/fixture/projects/-fixture/1f23.jsonl' }
          let(:reader) do
            Object.new.tap { |read| stub(read).call { 'bypassPermissions' } }
          end
          let(:pattern) { "/fixture/.claude/projects/*/#{session}.jsonl" }

          before do
            stub(Env).home { '/fixture' }
            stub(Files).glob(pattern) { [jsonl] }
            stub(Files).mtime(jsonl) { Time.at(0) }
            stub(Claude::Transcript::PermissionMode).new(jsonl) { reader }
            mock(Shell).capture3(
              *start, '--settings', settings, skip, chdir: folder
            ) { [out, err, status] }
          end

          it('resumes with the settings and the skip flag once') { sut.call }
        end

        context 'when claude fails' do
          let(:ok) { false }
          let(:err) { "starting\nno room ⑂🦦\n" }

          it('raises the last line that claude printed') do
            expect { sut.call }.to raise_error(failed, 'no room ⑂🦦')
          end
        end

        context 'when the session is live and no registry is given' do
          let(:live) { [row] }
          let(:sut) { described_class.new(name, session, folder, parked) }

          before { dont_allow(Run::ResumeFlags).loaded }

          it('reads no roster') { expect(sut.call).to be false }
        end

        context 'when the home has both files on disk' do
          let(:disk) { ["#{home}/CLAUDE.md", "#{home}/CLAUDE.local.md"] }
          let(:both) do
            hooks = %w[CLAUDE.md CLAUDE.local.md].map do |file|
              {
                'type' => 'command',
                'command' => "#{bin} home_file #{home}/#{file}"
              }
            end
            JSON.generate(
              'hooks' => { 'SessionStart' => [{ 'hooks' => hooks }] }
            )
          end

          before do
            mock(Shell).capture3(
              *start, '--settings', both, chdir: folder
            ) { [out, err, status] }
          end

          it(
            'resumes with the settings that hold both hooks and no skip flag'
          ) do
            sut.call
          end
        end

        context 'when the wake gets no parked file and no roster' do
          let(:sut) { described_class.new(name, session, folder) }

          before do
            mock(Parked).new { parked }
            mock(Run::ResumeFlags).loaded { registry }
            mock(Shell).capture3(
              *start, '--settings', settings, chdir: folder
            ) { [out, err, status] }
          end

          it('reads the default parked file and roster and resumes') do
            sut.call
          end
        end

        context 'when the wake gets no roster' do
          let(:sut) { described_class.new(name, session, folder, parked) }

          before do
            mock(Run::ResumeFlags).loaded { registry }
            mock(Shell).capture3(
              *start, '--settings', settings, chdir: folder
            ) { [out, err, status] }
          end

          it('resumes with the default roster') { sut.call }
        end

        context 'when the parked row has flags and no settings' do
          let(:rows) do
            { 'robin' => { 'id' => session, 'flags' => ['--model', 'opus'] } }
          end

          before do
            dont_allow(Run::ResumeFlags).loaded
            mock(Shell).capture3(
              *start, '--model', 'opus', '--settings', settings, chdir: folder
            ) { [out, err, status] }
          end

          it('resumes with the roster of the wake, not the default one') do
            sut.call
          end
        end

        context 'when a stopped dude of a dom wakes' do
          let(:all) { [row] }
          let(:known) { { 'robin' => { 'home' => home, 'dom' => 'fig' } } }
          let(:registry) { fig_registry }
          let(:mover) { Object.new.tap { |move| stub(move).call } }

          before do
            stub(Move).new('fig', name, place: folder, job: job) { mover }
            stub(Claude::Cli).start('respawn', job, chdir: folder)
            mock(Dom::Jobs::Sort).new('fig') { sorter }
            mock(sorter).call
          end

          it('sorts the dom of the dude once it wakes') { sut.call }
        end

        context 'when a stopped dude of a dom fails to wake' do
          let(:all) { [row] }
          let(:known) { { 'robin' => { 'home' => home, 'dom' => 'fig' } } }
          let(:registry) { fig_registry }
          let(:mover) { Object.new.tap { |move| stub(move).call } }

          before do
            stub(Move).new('fig', name, place: folder, job: job) { mover }
            stub(Claude::Cli).start('respawn', job, chdir: folder) do
              raise failed, 'no room'
            end
            dont_allow(Dom::Jobs::Sort).new
          end

          it('does not sort the dom') do
            expect { sut.call }.to raise_error(failed, 'no room')
          end
        end

        context 'when a dude with no dom wakes' do
          before { dont_allow(Dom::Jobs::Sort).new }

          it('sorts no dom') { expect(sut.call).to eq(job) }
        end
      end
    end
  end
end
