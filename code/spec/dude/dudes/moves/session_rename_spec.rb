require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/session_rename'

module Dude
  module Dudes
    module Moves
      describe SessionRename do
        let(:sut) { described_class.new(id, new_name, homes, agents) }
        let(:id) { 'a1b2' }
        let(:old_name) { 'fig.wren' }
        let(:new_name) { 'plum.dew' }
        let(:homes) { {} }
        let(:agents) { {} }
        let(:fig) { '/home/otter/dev/fig' }
        let(:plum) { '/home/otter/dev/plum' }
        let(:oak) { '/home/otter/dev/oak' }
        let(:fig_link) { '/home/otter/link/fig' }
        let(:home) { '/home/otter' }
        let(:job) { "#{home}/.claude/jobs/j1/state.json" }
        let(:session) { "#{home}/.claude/sessions/101.json" }
        let(:other_file) { "#{home}/.claude/sessions/102.json" }
        let(:transcript) { "#{home}/.claude/projects/p1/#{id}.jsonl" }
        let(:flags) { ['--name', old_name, '--agent', 'claude'] }
        let(:job_state) do
          { 'sessionId' => id, 'name' => old_name, 'respawnFlags' => flags }
        end
        let(:texts) do
          {
            job => JSON.generate(job_state),
            session => JSON.generate('sessionId' => id),
            other_file => JSON.generate('sessionId' => 'e5f6')
          }
        end
        let(:globs) do
          {
            "#{home}/.claude/jobs/*/state.json" => [job],
            "#{home}/.claude/sessions/*.json" => [session, other_file],
            "#{home}/.claude/projects/*/#{id}.jsonl" => [transcript]
          }
        end
        let(:link) { false }
        let(:named) { { 'name' => new_name, 'nameSource' => 'user' } }
        let(:wanted_flags) { ['--name', new_name, '--agent', 'claude'] }
        let(:job_changes) { named.merge('respawnFlags' => wanted_flags) }
        let(:job_file) { Object.new }
        let(:session_file) { Object.new }
        let(:other_state) { Object.new }
        let(:title_line) do
          line = { type: 'custom-title', customTitle: new_name, sessionId: id }
          "#{line.to_json}\n"
        end
        let(:name_line) do
          line = { type: 'agent-name', agentName: new_name, sessionId: id }
          "#{line.to_json}\n"
        end
        let(:setting_line) do
          %({"type":"agent-setting","agentSetting":"dew","sessionId":"#{id}"}\n)
        end
        let(:wren_line) do
          line = { type: 'agent-setting', agentSetting: 'wren', sessionId: id }
          "#{line.to_json}\n"
        end
        let(:written) { title_line + name_line }

        before do
          stub(Env).home { home }
          globs.each { |pattern, paths| stub(Files).glob(pattern) { paths } }
          texts.each { |path, text| stub(Files).read(path) { text } }
          stub(Files).symlink?(transcript) { link }
        end

        context 'with a job' do
          before do
            mock(Claude::Job::StateFile).new(job) { job_file }
            mock(job_file).merge(job_changes)
            mock(Claude::Job::StateFile).new(session) { session_file }
            mock(session_file).merge(named)
          end

          describe 'job' do
            let(:moved_flags) { ['--add-dir', plum] }

            before { stub(Files).write(transcript, written, mode: 'a') { 0 } }

            context 'with the flags of the session' do
              it('gives the job the new name and the --name value') { sut.call }
            end

            context 'with an agent in agents' do
              let(:agents) { { 'wren' => 'dew' } }
              let(:flags) { ['--agent', 'wren'] }
              let(:wanted_flags) { ['--agent', 'dew'] }
              let(:written) { title_line + name_line + setting_line }

              it('gives the agent its name') { sut.call }
            end

            context 'with an agent that is not in agents' do
              let(:agents) { { 'wren' => 'dew' } }
              let(:flags) { ['--agent', 'claude'] }
              let(:wanted_flags) { flags }

              it('keeps the agent') { sut.call }
            end

            context 'with a fork whose agent is its parent agent' do
              let(:agents) { { 'otter' => 'wren' } }
              let(:new_name) { 'wren ⑂ dew' }
              let(:flags) { ['--name', 'otter ⑂ fig', '--agent', 'otter'] }
              let(:wanted_flags) { ['--name', new_name, '--agent', 'wren'] }
              let(:written) { title_line + name_line + wren_line }

              it('fork gets name and agent') { sut.call }
            end

            context 'with a home that is in homes' do
              let(:homes) { { fig => plum } }
              let(:flags) { ['--add-dir', fig] }
              let(:wanted_flags) { moved_flags }

              it('moves the home flag') { sut.call }
            end

            context 'with a home in another spelling' do
              let(:homes) { { fig => plum } }
              let(:flags) { ['--add-dir', fig_link] }
              let(:wanted_flags) { moved_flags }

              before { stub(Files).identical?(fig_link, fig) { true } }

              it('moves a linked home') { sut.call }
            end

            context 'with two --add-dir and one that is not a home' do
              let(:homes) { { fig => plum } }
              let(:flags) { ['--add-dir', fig, '--add-dir', oak] }
              let(:wanted_flags) { ['--add-dir', plum, '--add-dir', oak] }

              before { stub(Files).identical?(oak, fig) { false } }

              it('changes only the home') { sut.call }
            end

            context(
              'with a value equal to a home that is not after --add-dir'
            ) do
              let(:homes) { { fig => plum } }
              let(:flags) { ['--settings', fig] }
              let(:wanted_flags) { flags }

              it('keeps the value') { sut.call }
            end

            context 'without respawnFlags' do
              let(:job_state) { { 'sessionId' => id, 'name' => old_name } }
              let(:job_changes) { named }

              it('gives the job no respawnFlags') { sut.call }
            end

            context 'with only a resume session id' do
              let(:job_state) do
                {
                  'resumeSessionId' => id,
                  'name' => old_name,
                  'respawnFlags' => flags
                }
              end

              it('finds the job by its resume session id') { sut.call }
            end
          end

          describe 'session' do
            before do
              stub(Files).write(transcript, written, mode: 'a') { 0 }
              dont_allow(Claude::Job::StateFile).new(other_file)
            end

            it('gets the new name too') { sut.call }
            it('changes no other session') { sut.call }
          end

          context 'with two sessions of the id' do
            let(:texts) do
              super().merge(other_file => JSON.generate('sessionId' => id))
            end

            before do
              stub(Files).write(transcript, written, mode: 'a') { 0 }
              mock(Claude::Job::StateFile).new(other_file) { other_state }
              mock(other_state).merge(named)
            end

            it('renames both sessions') { sut.call }
          end

          describe 'transcript' do
            context 'with the name lines' do
              before { mock(Files).write(transcript, written, mode: 'a') }

              it('appends the custom title and the agent name once') do
                sut.call
              end
            end

            context 'with lines false' do
              let(:sut) do
                described_class.new(id, new_name, homes, agents, lines: false)
              end

              before { dont_allow(Files).write }

              it('renames the session only') { sut.call }
            end

            context 'with an agent that changed' do
              let(:agents) { { 'wren' => 'dew' } }
              let(:flags) { ['--agent', 'wren'] }
              let(:wanted_flags) { ['--agent', 'dew'] }
              let(:written) { title_line + name_line + setting_line }

              before { mock(Files).write(transcript, written, mode: 'a') }

              it('appends the agent setting too') { sut.call }
            end

            context 'with a job that has no respawnFlags' do
              let(:job_state) { { 'sessionId' => id, 'name' => old_name } }
              let(:job_changes) { named }
              let(:agents) { { old_name => 'dew' } }

              before { mock(Files).write(transcript, written, mode: 'a') }

              it('appends no agent setting for a job without flags') do
                sut.call
              end
            end

            context 'when the job already has the new name' do
              let(:job_state) do
                {
                  'sessionId' => id,
                  'name' => new_name,
                  'respawnFlags' => flags
                }
              end

              before { mock(Files).write(transcript, written, mode: 'a') }

              it('appends the name lines') { sut.call }
            end

            context 'when it is a symlink' do
              let(:link) { true }

              before { dont_allow(Files).write }

              it('appends nothing') { sut.call }
            end
          end
        end

        context 'without a job' do
          let(:globs) do
            {
              "#{home}/.claude/jobs/*/state.json" => [],
              "#{home}/.claude/sessions/*.json" => [session],
              "#{home}/.claude/projects/*/#{id}.jsonl" => [transcript]
            }
          end

          before do
            mock(Claude::Job::StateFile).new(session) { session_file }
            mock(session_file).merge(named)
            dont_allow(Claude::Job::StateFile).new(job)
          end

          context 'the session' do
            before { stub(Files).write(transcript, written, mode: 'a') { 0 } }

            it('renames a jobless session') { sut.call }
            it('changes no job') { sut.call }
          end

          context 'the transcript' do
            before { mock(Files).write(transcript, written, mode: 'a') }

            it('appends the name lines without an agent setting') { sut.call }
          end
        end

        context 'without an id' do
          let(:id) { nil }
          let(:job_state) { { 'name' => old_name, 'respawnFlags' => flags } }
          let(:texts) do
            {
              job => JSON.generate(job_state),
              session => JSON.generate('name' => old_name),
              other_file => JSON.generate('sessionId' => 'e5f6')
            }
          end
          let(:globs) do
            {
              "#{home}/.claude/jobs/*/state.json" => [job],
              "#{home}/.claude/sessions/*.json" => [session, other_file],
              "#{home}/.claude/projects/*/#{id}.jsonl" => []
            }
          end

          before do
            dont_allow(Files).write
            dont_allow(Claude::Job::StateFile).new
          end

          it('changes nothing') { sut.call }
        end
      end
    end
  end
end
