require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/resume_flags'

module Dude
  module Dudes
    describe ResumeFlags do
      let(:home) { '/fixture/home/robin' }
      let(:known) { { 'robin' => { 'home' => home } } }
      let(:registry) do
        Object.new.tap { |roster| stub(roster).known_rows { known } }
      end
      let(:names) { %w[CLAUDE.md CLAUDE.local.md] }
      let(:present) { names }
      let(:disk) do
        Object.new.tap do |disk_double|
          names.each do |name|
            stub(disk_double).file?("#{home}/#{name}") do
              present.include?(name)
            end
          end
        end
      end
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

      before { stub(Resume).disk.with_no_args { disk } }

      context 'when both files are there' do
        before do
          mock(Birth.start).settings(home, names) { hook_json }
        end

        it('gives both hooks') { expect(settings_run).to eq(hooked) }
      end

      context 'when only the local file is there' do
        let(:present) { local_only }

        before do
          mock(Birth.start).settings(home, local_only) { hook_json }
        end

        it('gives the local hook') { expect(settings_run).to eq(hooked) }
      end

      context 'when no file is there' do
        let(:present) { [] }

        before { dont_allow(Birth.start).settings }

        it('gives no settings with no file') { expect(settings_run).to eq([]) }
      end

      context 'when the dude is a fork with no home' do
        let(:known) { { 'robin' => { 'parent' => 'code', 'fork' => 'pomo' } } }

        before { dont_allow(Birth.start).settings }

        it('gives no settings with no home') { expect(settings_run).to eq([]) }
      end

      context 'when the settings and the skip flag are there' do
        before do
          mock(Birth.start).settings(home, names) { hook_json }
        end

        it('gives settings, then skip') { expect(flags_run).to eq(hooked_skip) }
      end

      context 'when no file is there and the skip flag is there' do
        let(:present) { [] }

        before { dont_allow(Birth.start).settings }

        it('gives only the skip flag') { expect(flags_run).to eq([flag_text]) }
      end

      context 'when the skip flag is not there' do
        let(:word_list) { [] }

        before do
          mock(Birth.start).settings(home, names) { hook_json }
        end

        it('gives the settings') { expect(flags_run).to eq(hooked) }
      end

      context 'when no file is there and no skip flag is there' do
        let(:present) { [] }
        let(:word_list) { [] }

        before { dont_allow(Birth.start).settings }

        it('gives no flags') { expect(flags_run).to eq([]) }
      end

      context 'when the skip flag is not given' do
        before do
          mock(Resume).skip_flag(session) { asker }
          mock(Birth.start).settings(home, names) { hook_json }
        end

        it('builds a default skip flag') do
          expect(default_run).to eq(hooked_skip)
        end
      end

      context 'when the roster is loaded' do
        let(:roster) { Object.new }

        before do
          mock(Transcript).registry { roster }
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
          stub(Birth.start).settings(home, ['CLAUDE.md']) { hook }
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
      end
    end
  end
end
