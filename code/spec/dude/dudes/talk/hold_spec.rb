require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/talk/hold'

module Dude
  module Dudes
    module Talk
      describe Hold do
        let(:id) { 'live' }
        let(:path) { "/fixture/.claude/jobs/#{id}/state.json" }
        let(:state) { job_json(['--dangerously-skip-permissions']) }
        let(:rows) { [agent_row('live')] }
        let(:mode) { 'default' }
        let(:init) do
          line = JSON.generate(
            type: 'system', subtype: 'init', permissionMode: mode
          )
          "#{line}\n"
        end
        let(:out) { init }
        let(:sut) { described_class.new('donny', out, rows) }

        def job_json(flags)
          JSON.generate(name: 'donny', respawnFlags: flags)
        end

        def agent_row(id, name = 'donny')
          { 'id' => id, 'name' => name, 'pid' => 4242, 'state' => 'idle' }
        end

        context 'with the jobs given' do
          before { stub(env).claude { '/fixture/.claude' } }
          before { mock(files).text(path) { state } }

          it('holds when the dude has no prompts') do
            expect(sut.held?).to be true
          end

          context 'when the dude runs with prompts' do
            let(:state) { job_json(['--name', 'donny']) }

            it('sends when both run with prompts') do
              expect(sut.held?).to be false
            end
          end

          context 'when the mode is given as two entries' do
            let(:state) { job_json(%w[--permission-mode bypassPermissions]) }

            it('holds') { expect(sut.held?).to be true }
          end

          context 'when the mode is given with an equals sign' do
            let(:state) { job_json(['--permission-mode=bypassPermissions']) }

            it('holds') { expect(sut.held?).to be true }
          end

          context 'when the mode is another one' do
            let(:state) { job_json(%w[--permission-mode plan]) }

            it('sends') { expect(sut.held?).to be false }
          end

          context 'when the state file is missing' do
            let(:state) { nil }

            it('sends') { expect(sut.held?).to be false }
          end

          context 'when the state file is broken' do
            let(:state) { '{not json' }

            it('sends') { expect(sut.held?).to be false }
          end

          context 'when the state file is no hash' do
            let(:state) { '[1]' }

            it('sends') { expect(sut.held?).to be false }
          end

          context 'when the sender output is no hash' do
            let(:out) { "[1]\n" }

            it('sends') { expect(sut.held?).to be false }
          end

          context 'when the state has no flags' do
            let(:state) { JSON.generate(name: 'donny') }

            it('sends') { expect(sut.held?).to be false }
          end

          context 'when a row of another dude comes first' do
            let(:rows) { [agent_row('aaa', 'wren'), agent_row('live')] }

            it('holds') { expect(sut.held?).to be true }
          end

          context 'when the sender runs with no prompts' do
            let(:mode) { 'bypassPermissions' }

            it('sends when both have no prompts') do
              expect(sut.held?).to be false
            end

            context 'when the dude runs with prompts' do
              let(:state) { job_json(['--name', 'donny']) }

              it('sends') { expect(sut.held?).to be false }
            end
          end

          context 'when the sender gives no permission mode' do
            let(:init) { "#{JSON.generate(type: 'system', subtype: 'init')}\n" }

            it('sends') { expect(sut.held?).to be false }
          end

          context 'when a blank line comes before the system line' do
            let(:out) { "\n#{init}" }

            it('holds') { expect(sut.held?).to be true }
          end
        end

        context 'without one live row' do
          before { dont_allow(files).text }

          context 'when there is no live row' do
            let(:rows) { [] }

            it('sends') { expect(sut.held?).to be false }
          end

          {
            'in order' => %w[aaa live],
            'reversed' => %w[live aaa]
          }.each do |order, ids|
            context "when two rows have the name, #{order}" do
              let(:rows) { ids.map { |row_id| agent_row(row_id) } }

              it('sends') { expect(sut.held?).to be false }
            end
          end
        end

        describe '.bypass?' do
          let(:bypassed) do
            "#{JSON.generate(permissionMode: 'bypassPermissions')}\n"
          end
          let(:bypass_fn) { described_class.method(:bypass?) }

          it('is true with no prompts') do
            expect(bypass_fn[bypassed]).to be true
          end

          it('is false with prompts') { expect(bypass_fn[init]).to be false }
        end

        describe '.first_line' do
          let(:line) { described_class.first_line(text) }

          context 'when the text is blank' do
            let(:text) { " \n" }

            it('is empty') { expect(line).to eq '' }
          end

          context 'when the text has two lines' do
            let(:text) { "one\ntwo\n" }

            it('is the first one') { expect(line).to eq "one\n" }
          end
        end
      end
    end
  end
end
