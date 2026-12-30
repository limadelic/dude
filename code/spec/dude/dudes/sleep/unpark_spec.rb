require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/env'
require_relative '../../../../lib/dude/dudes/sleep/unpark'
require_relative '../../../../lib/dude/dudes/sleep/run/skip_flag'

module Dude
  module Dudes
    module Sleep
      describe Unpark do
        let(:failed) { Claude::Failure::Failed }
        let(:sut) do
          described_class.new('robin', parked, nil, registry, transcripts)
        end
        let(:session) { '1f23195b-1111-4222-8333-444455556666' }
        let(:cwd) { '/fixture/dom/robin' }
        let(:home) { '/fixture/home/robin' }
        let(:bin) { '/fixture/bin/dude' }
        let(:skip) { '--dangerously-skip-permissions' }
        let(:rows) { { 'robin' => { 'id' => session, 'cwd' => cwd } } }
        let(:parked) { Object.new.tap { |file| stub(file).read { rows } } }
        let(:known) { {} }
        let(:registry) do
          Object.new.tap { |roster| stub(roster).known_rows { known } }
        end
        let(:transcripts) do
          Object.new.tap { |files| stub(files).new(session) { transcript } }
        end
        let(:transcript) do
          Object.new.tap { |file| stub(file).exist? { found } }
        end
        let(:found) { true }
        let(:skips) { [] }
        let(:skip_flag) { Object.new.tap { |flag| stub(flag).call { skips } } }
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
        let(:unset) do
          { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }
        end
        let(:status) { Object.new.tap { |done| stub(done).success? { ok } } }
        let(:ok) { true }
        let(:out) { "backgrounded · 1a2b3c4d · robin\n" }
        let(:err) { '' }
        let(:exists) { true }

        before do
          stub(Env).bin { bin }
          stub(Run::SkipFlag).new(session) { skip_flag }
          stub(Files).directory?(cwd) { exists }
          stub(Shell).capture3 { [out, err, status] }
          stub(Files).file? { |file| disk.include?(file) }
        end

        context 'when the saved row has no flags' do
          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes the saved session under its name in its folder') do
            sut.call
          end
        end

        context 'when the saved row has the skip flag from the resume' do
          let(:skips) { [skip] }

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              skip, chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes with the skip flag after the name') { sut.call }
        end

        context 'when a dead dude was parked with its flags' do
          let(:rows) do
            { 'robin' => { 'id' => session, 'cwd' => cwd, 'flags' => [skip] } }
          end

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              skip, chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes the same session in its folder with its flags') do
            sut.call
          end
        end

        context 'when the saved flags hold the name and the settings' do
          let(:rows) do
            {
              'robin' => {
                'id' => session, 'cwd' => cwd,
                'flags' => ['--name', 'robin', '--settings', 'saved.json']
              }
            }
          end

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--resume', session,
              '--name', 'robin', '--settings', 'saved.json', chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes with no second name and no second settings') { sut.call }
        end

        context 'when claude starts the dude' do
          before { dont_allow(parked).forget }

          it('returns the job id') { expect(sut.call).to eq('1a2b3c4d') }
        end

        context 'when claude prints no job id' do
          let(:out) { "no job\n" }
          let(:text) { 'claude gave no job id' }

          it('raises that claude gave no job id') do
            expect { sut.call }.to raise_error(Claude::Failure::Failed, text)
          end
        end

        context 'when claude fails' do
          let(:ok) { false }
          let(:err) { "no room\n" }

          before { dont_allow(parked).forget }

          it('raises the last line') do
            expect { sut.call }.to raise_error(failed, 'no room')
          end
        end

        context 'when the session has no transcript' do
          let(:found) { false }
          let(:text) { 'robin has no session to bring back' }

          before do
            dont_allow(Shell).capture3
            dont_allow(parked).forget
          end

          it('raises that the dude has no session to bring back') do
            expect { sut.call }.to raise_error(Claude::Failure::Failed, text)
          end
        end

        context 'when the folder of the row is gone' do
          let(:exists) { false }
          let(:text) { "no folder #{cwd}" }

          before do
            dont_allow(Shell).capture3
            dont_allow(parked).forget
          end

          it('raises that there is no folder') do
            expect { sut.call }.to raise_error(Claude::Failure::Failed, text)
          end
        end

        context 'when the row has flags' do
          let(:rows) do
            {
              'robin' => {
                'id' => session, 'cwd' => cwd,
                'flags' => ['--add-dir', cwd, '--model', 'opus']
              }
            }
          end

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              '--add-dir', cwd, '--model', 'opus', chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes with the flags after the resume') { sut.call }
        end

        context 'when the flags have no skip flag' do
          let(:rows) do
            {
              'robin' => {
                'id' => session, 'cwd' => cwd, 'flags' => ['--model', 'opus']
              }
            }
          end

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              '--model', 'opus', chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes without it') { sut.call }
        end

        context 'when the saved flags have the name' do
          let(:rows) do
            {
              'robin' => {
                'id' => session, 'cwd' => cwd,
                'flags' => ['--name', 'robin', '--model', 'opus']
              }
            }
          end

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--resume', session,
              '--name', 'robin', '--model', 'opus', chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes with the name once') { sut.call }
        end

        context 'when the roster has the home of the dude' do
          let(:known) { { 'robin' => { 'home' => home } } }

          context 'when the saved flags have no settings' do
            before do
              mock(Shell).capture3(
                unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
                '--settings', settings, chdir: cwd
              ) { [out, err, status] }
            end

            it('resumes with the settings of the home after the flags') do
              sut.call
            end
          end

          context 'when the saved flags have the settings' do
            let(:rows) do
              {
                'robin' => {
                  'id' => session, 'cwd' => cwd,
                  'flags' => ['--settings', settings, '--model', 'opus']
                }
              }
            end

            before do
              mock(Shell).capture3(
                unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
                '--settings', settings, '--model', 'opus', chdir: cwd
              ) { [out, err, status] }
            end

            it('resumes with the settings once, unchanged') { sut.call }
          end
        end

        context 'when a dead dude is removed for rm and then comes back' do
          let(:rows) do
            { 'robin' => { 'id' => session, 'cwd' => cwd, 'flags' => [skip] } }
          end

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              skip, chdir: cwd
            ) { [out, err, status] }
          end

          it('comes back with the same session, folder and flag, once') do
            sut.call
          end
        end

        context 'when the dude has a folder of its own' do
          let(:sut) do
            described_class.new(
              'robin', parked, '/fixture/elsewhere', registry, transcripts
            )
          end

          before do
            stub(Files).directory?('/fixture/elsewhere') { true }
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              chdir: '/fixture/elsewhere'
            ) { [out, err, status] }
          end

          it('resumes in the folder it was given') { sut.call }
        end

        context 'when the dude has no registry given' do
          let(:sut) do
            described_class.new('robin', parked, nil, nil, transcripts)
          end

          before do
            mock(Run::ResumeFlags).loaded { registry }
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              chdir: cwd
            ) { [out, err, status] }
          end

          it('reads the default roster') { sut.call }
        end

        context 'when the dude has no row' do
          let(:rows) { {} }

          before { dont_allow(Shell).capture3 }

          it('runs nothing and returns nil') { expect(sut.call).to be_nil }
        end

        context 'when the dude has no row and no registry is given' do
          let(:rows) { {} }
          let(:sut) { described_class.new('robin', parked) }

          before { dont_allow(Run::ResumeFlags).loaded }

          it('reads no roster') { expect(sut.call).to be_nil }
        end

        context 'when the saved flags have the name as one token' do
          let(:rows) do
            {
              'robin' => {
                'id' => session, 'cwd' => cwd,
                'flags' => ['--name=robin', '--model', 'opus']
              }
            }
          end

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--resume', session,
              '--name=robin', '--model', 'opus', chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes with the name once') { sut.call }
        end

        context 'when the saved flags have the settings as one token' do
          let(:known) { { 'robin' => { 'home' => home } } }
          let(:rows) do
            {
              'robin' => {
                'id' => session, 'cwd' => cwd,
                'flags' => ["--settings=#{settings}", '--model', 'opus']
              }
            }
          end

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              "--settings=#{settings}", '--model', 'opus', chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes with the settings once, unchanged') { sut.call }
        end

        context 'when the row has a home and no settings flag' do
          let(:known) { { 'robin' => { 'home' => home } } }
          let(:rows) do
            {
              'robin' => {
                'id' => session, 'cwd' => cwd, 'flags' => ['--model', 'opus']
              }
            }
          end

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              '--model', 'opus', '--settings', settings, chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes with the settings and no skip flag') { sut.call }
        end

        context 'when the home has both files on disk' do
          let(:known) { { 'robin' => { 'home' => home } } }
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
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              '--settings', both, chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes with the settings that hold both hooks') { sut.call }
        end

        context 'when the transcript says bypass and the row has no flags' do
          let(:skips) { [skip] }

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              skip, chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes with the skip flag') { sut.call }
        end

        context 'when the transcript says bypass and the saved flags are []' do
          let(:skips) { [skip] }
          let(:rows) do
            { 'robin' => { 'id' => session, 'cwd' => cwd, 'flags' => [] } }
          end

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes with no skip flag') { sut.call }
        end

        context 'when the saved flags have the skip flag' do
          let(:rows) do
            { 'robin' => { 'id' => session, 'cwd' => cwd, 'flags' => [skip] } }
          end

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              skip, chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes with the skip flag once') { sut.call }
        end

        context(
          'when the saved flags have no skip and the transcript says bypass'
        ) do
          let(:skips) { [skip] }
          let(:rows) do
            {
              'robin' => {
                'id' => session, 'cwd' => cwd, 'flags' => ['--model', 'opus']
              }
            }
          end

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              '--model', 'opus', chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes without the skip flag') { sut.call }
        end

        context 'when the saved flags have the permission mode bypass' do
          let(:rows) do
            {
              'robin' => {
                'id' => session, 'cwd' => cwd,
                'flags' => ['--permission-mode', 'bypassPermissions']
              }
            }
          end

          before do
            mock(Shell).capture3(
              unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
              '--permission-mode', 'bypassPermissions', chdir: cwd
            ) { [out, err, status] }
          end

          it('resumes with the permission mode once') { sut.call }
        end
      end
    end
  end
end
