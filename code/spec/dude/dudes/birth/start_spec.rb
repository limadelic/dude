require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/start'

module Dude
  module Dudes
    module Birth
      describe Start do
        let(:sut) { described_class.new(name, folder, home) }
        let(:name) { 'robin' }
        let(:folder) { '/fixture/dom/fig' }
        let(:home) { '/fixture/home/robin' }
        let(:user) { '/fixture/user' }
        let(:job) { '1a2b3c4d' }
        let(:session) { '1f23195b-1111-4222-8333-444455556666' }
        let(:state) { "#{user}/.claude/jobs/#{job}/state.json" }
        let(:stored) { { 'sessionId' => session } }
        let(:failed) { Claude.failed }
        let(:unset) do
          {
            'ANTHROPIC_MODEL' => nil,
            'CLAUDE_CODE_SUBAGENT_MODEL' => nil
          }
        end
        let(:argv) do
          [
            'claude', '--bg', '--name', name,
            '--settings', hooks(home, 'CLAUDE.md', 'CLAUDE.local.md'),
            '--dangerously-skip-permissions',
            'Say your name and your job in one line.'
          ]
        end
        let(:ok) { true }
        let(:status) { Object.new }
        let(:out) { "backgrounded · #{job} · robin\n" }
        let(:err) { '' }

        before do
          stub(Env).bin { '/fixture/bin/dude' }
          stub(env).home { user }
          stub(Files).directory?(folder) { true }
          stub(status).success? { ok }
          stub(Files).json(state) { stored }
          mock(Shell).capture3(unset, *argv, chdir: folder) do
            [out, err, status]
          end
        end

        def start
          sut.call
        end

        def hooks(dir, *files)
          list = files.map { |file| hook(dir, file) }
          JSON.generate('hooks' => { 'SessionStart' => [{ 'hooks' => list }] })
        end

        def hook(dir, file)
          command = "/fixture/bin/dude home_file #{dir}/#{file}"
          { 'type' => 'command', 'command' => command }
        end

        it('runs claude with the arguments and no model') { sut.call }

        it('returns the session id of the job') { expect(start).to eq(session) }

        context 'when claude prints lines after the job line' do
          let(:out) { "backgrounded · #{job} · robin\nhint one\nhint two\n" }

          it('returns the id after the hints') { expect(start).to eq(session) }
        end

        context 'when the state file is missing' do
          let(:stored) { nil }
          let(:text) { 'the session did not start' }

          it('raises for no state') do
            expect { start }.to raise_error(failed, text)
          end
        end

        context 'when the state file is broken' do
          let(:stored) { raise files.broken }
          let(:parse) { files.broken }

          it('raises the parse error') do
            expect { start }.to raise_error(parse)
          end
        end

        context 'when claude fails' do
          let(:ok) { false }
          let(:err) { "starting\nno room\n" }
          let(:text) { 'no room' }

          it('raises the last line') do
            expect { start }.to raise_error(failed, text)
          end
        end

        context 'when claude gives no job id' do
          let(:out) { "started\n" }
          let(:text) { 'claude gave no job id' }

          it('raises for no job id') do
            expect { start }.to raise_error(failed, text)
          end
        end
      end
    end
  end
end

module Dude
  module Dudes
    module Birth
      describe Start, '.settings' do
        before { stub(Env).bin { '/fixture/bin/dude' } }

        let(:home) { '/fixture/home/robin' }
        let(:one) { hooks(home, 'CLAUDE.md') }
        let(:both) { hooks(home, 'CLAUDE.md', 'CLAUDE.local.md') }
        let(:spaced) { hooks('/fixture/my\\ home', 'CLAUDE.md') }
        let(:one_file) { described_class.settings(home, %w[CLAUDE.md]) }
        let(:defaults) { described_class.settings(home) }
        let(:escaped) do
          described_class.settings('/fixture/my home', %w[CLAUDE.md])
        end

        def hooks(dir, *files)
          list = files.map { |file| hook(dir, file) }
          JSON.generate('hooks' => { 'SessionStart' => [{ 'hooks' => list }] })
        end

        def hook(dir, file)
          command = "/fixture/bin/dude home_file #{dir}/#{file}"
          { 'type' => 'command', 'command' => command }
        end

        it('gives one hook for one file') { expect(one_file).to eq(one) }

        it('gives a hook for each default file') do
          expect(defaults).to eq(both)
        end

        it('escapes a space in the home') { expect(escaped).to eq(spaced) }
      end
    end
  end
end
