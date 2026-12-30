require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/sleep/run/resume_flags'

module Dude
  module Dudes
    describe Sleep::Run::ResumeFlags do
      let(:home) { '/fixture/home/robin' }
      let(:known) { { 'robin' => { 'home' => home } } }
      let(:registry) do
        Object.new.tap { |roster| stub(roster).known_rows { known } }
      end
      let(:names) { %w[CLAUDE.md CLAUDE.local.md] }
      let(:present) { names }
      let(:local_only) { ['CLAUDE.local.md'] }
      let(:session) { '1f23195b-1111-4222-8333-444455556666' }
      let(:flag_text) { '--dangerously-skip-permissions' }
      let(:word_list) { [flag_text] }
      let(:asker) { Object.new.tap { |flag| stub(flag).call { word_list } } }
      let(:hook_json) { '{"hooks":{}}' }
      let(:hooked) { ['--settings', hook_json] }
      let(:hooked_skip) { ['--settings', hook_json, flag_text] }
      let(:settings_run) { described_class.settings('robin', registry) }
      let(:flags_run) do
        described_class.flags('robin', registry, session, skip: asker)
      end
      let(:default_run) { described_class.flags('robin', registry, session) }

      before do
        names.each do |name|
          stub(Files).file?("#{home}/#{name}") { present.include?(name) }
        end
      end

      context 'when both files are there' do
        before { mock(Birth::Start).settings(home, names) { hook_json } }

        it('gives both hooks') { expect(settings_run).to eq(hooked) }
      end

      context 'when only the local file is there' do
        let(:present) { local_only }

        before { mock(Birth::Start).settings(home, local_only) { hook_json } }

        it('gives the local hook') { expect(settings_run).to eq(hooked) }
      end

      context 'when no file is there' do
        let(:present) { [] }

        before { dont_allow(Birth::Start).settings }

        it('gives no settings with no file') { expect(settings_run).to eq([]) }
      end

      context 'when the dude is a fork with no home' do
        let(:known) { { 'robin' => { 'parent' => 'code', 'fork' => 'pomo' } } }

        before { dont_allow(Birth::Start).settings }

        it('gives no settings with no home') { expect(settings_run).to eq([]) }
      end

      context 'when the settings and the skip flag are there' do
        before { mock(Birth::Start).settings(home, names) { hook_json } }

        it('gives settings, then skip') { expect(flags_run).to eq(hooked_skip) }
      end

      context 'when no file is there and the skip flag is there' do
        let(:present) { [] }

        before { dont_allow(Birth::Start).settings }

        it('gives only the skip flag') { expect(flags_run).to eq([flag_text]) }
      end

      context 'when the skip flag is not there' do
        let(:word_list) { [] }

        before { mock(Birth::Start).settings(home, names) { hook_json } }

        it('gives the settings') { expect(flags_run).to eq(hooked) }
      end

      context 'when no file is there and no skip flag is there' do
        let(:present) { [] }
        let(:word_list) { [] }

        before { dont_allow(Birth::Start).settings }

        it('gives no flags') { expect(flags_run).to eq([]) }
      end

      context 'when the skip flag is not given' do
        before do
          mock(Sleep::Run::SkipFlag).new(session) { asker }
          mock(Birth::Start).settings(home, names) { hook_json }
        end

        it('builds a default skip flag') do
          expect(default_run).to eq(hooked_skip)
        end
      end

      context 'when the roster is loaded' do
        let(:roster) { Object.new }

        before do
          mock(Roster::Reader).new { roster }
          mock(roster).load
        end

        it('loads the roster') { expect(described_class.loaded).to eq(roster) }
      end

      context 'when the name is a fork of the dude' do
        let(:known) do
          {
            'robin' => { 'home' => home },
            'robin ⑂ kit' => {
              'parent' => 'robin', 'fork' => 'kit', 'id' => 'k9'
            }
          }
        end
        let(:hook) { 'settings with the hook of CLAUDE.md' }
        let(:settings) { described_class.settings('robin ⑂ kit', registry) }

        before do
          stub(Env).forks { '/forks' }
          stub(Files).exist?('/forks/k9') { false }
          stub(Birth::Start).settings(home, ['CLAUDE.md']) { hook }
        end

        it 'gives the settings with the hook of the parent CLAUDE.md only' do
          expect(settings).to eq(['--settings', hook])
        end

        context 'when the parent has no home' do
          let(:known) do
            {
              'robin' => {},
              'robin ⑂ kit' => { 'parent' => 'robin', 'fork' => 'kit' }
            }
          end

          it 'gives no settings with no parent home' do
            expect(settings).to eq([])
          end
        end

        context 'when the parent has no CLAUDE.md' do
          let(:present) { local_only }

          it 'gives no settings with no parent CLAUDE.md' do
            expect(settings).to eq([])
          end
        end

        context 'when the fork has its own folder' do
          before do
            stub(Files).exist?('/forks/k9') { true }
            stub(Files).file?('/forks/k9/CLAUDE.md') { true }
            mock(Birth::Start).settings('/forks/k9', ['CLAUDE.md']) { hook }
          end

          it('gives its hook') { expect(settings).to eq(['--settings', hook]) }
        end
      end
    end
  end
end
