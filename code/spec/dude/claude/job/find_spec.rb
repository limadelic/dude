require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/claude/job/find'

module Dude
  module Claude
    module Job
      describe Find do
        let(:sut) { described_class.new(key, value) }
        let(:home) { '/h' }
        let(:glob) { "#{home}/.claude/jobs/*/state.json" }
        let(:names) { jobs.keys }
        let(:jobs) do
          {
            'nag' => '{"name":"nag","sessionId":"sid-1"}',
            'kent' => '{"name":"kent","sessionId":"sid-2"}'
          }
        end

        before do
          stub(Env).home { home }
          stub(Files).glob(glob) { names.map { |name| path(name) } }
          jobs.each { |name, text| stub(Files).text(path(name)) { text } }
        end

        def path(name)
          "#{home}/.claude/jobs/#{name}/state.json"
        end

        context 'by session id' do
          let(:key) { 'sessionId' }
          let(:value) { 'sid-2' }

          it('finds the job by session id') do
            expect(sut.call).to eq(path('kent'))
          end
        end

        context 'by name' do
          let(:key) { 'name' }
          let(:value) { 'nag' }

          it('finds the job by name') { expect(sut.call).to eq(path('nag')) }
        end

        context 'when a broken job sorts first' do
          let(:key) { 'sessionId' }
          let(:value) { 'sid-2' }
          let(:jobs) { { 'a-broken' => '{ broken' }.merge(super()) }

          it('passes over the broken job') do
            expect(sut.call).to eq(path('kent'))
          end
        end

        context 'when two jobs hold the session' do
          let(:key) { 'sessionId' }
          let(:value) { 'sid-2' }
          let(:jobs) do
            {
              'kent' => '{"sessionId":"sid-2"}',
              'nag' => '{"sessionId":"sid-2"}'
            }
          end

          it('takes the first') { expect(sut.call).to eq(path('kent')) }
        end

        context 'when no job has the value' do
          let(:key) { 'name' }
          let(:value) { 'nobody' }

          it('finds no job for an unknown name') { expect(sut.call).to be_nil }
        end

        context 'when the value is nil and a job has no such key' do
          let(:key) { 'sessionId' }
          let(:value) { nil }
          let(:jobs) { super().merge('a-no-session' => '{"name":"nag"}') }

          it('finds no job for a nil value') { expect(sut.call).to be_nil }
        end

        context 'when a job file goes away after the glob' do
          let(:key) { 'sessionId' }
          let(:value) { 'sid-2' }
          let(:names) { ['a-gone', *jobs.keys] }

          before do
            stub(Files).text(path('a-gone')) { nil }
          end

          it('finds the next job') { expect(sut.call).to eq(path('kent')) }
        end

        describe '.session' do
          let(:found) { described_class.session(id) }
          let(:jobs) do
            {
              'a-resume' => '{"resumeSessionId":"sid-2"}',
              'nag' => '{"name":"nag","sessionId":"sid-1"}',
              'kent' => '{"name":"kent","sessionId":"sid-2"}',
              'elle' => '{"name":"elle","resumeSessionId":"sid-3"}'
            }
          end

          context 'by session id' do
            let(:id) { 'sid-1' }

            it('finds by session id') { expect(found).to eq(path('nag')) }
          end

          context 'by resume session id' do
            let(:id) { 'sid-3' }

            it('finds by resume id') { expect(found).to eq(path('elle')) }
          end

          context 'when two jobs fit' do
            let(:id) { 'sid-2' }

            it('prefers the session id match') do
              expect(found).to eq(path('kent'))
            end
          end

          context 'when no job has the session' do
            let(:id) { 'sid-9' }

            it('finds no job for a session') { expect(found).to be_nil }
          end
        end

        describe '.among' do
          let(:found) { described_class.among(list, id) }
          let(:nag) { { name: 'nag', sessionId: 'sid-1' } }
          let(:elle) do
            { name: 'elle', sessionId: 'sid-3', resumeSessionId: 'sid-4' }
          end
          let(:kent) { { name: 'kent', sessionId: 'sid-2' } }
          let(:list) { [nag, elle, kent] }

          context 'by session id' do
            let(:id) { 'sid-1' }

            it('finds the job by session id') { expect(found).to eq(nag) }
          end

          context 'by resume session id' do
            let(:id) { 'sid-4' }

            it('finds the job by resume id') { expect(found).to eq(elle) }
          end

          context 'when a session id comes later than a resume id' do
            let(:later) { { name: 'dan', sessionId: 'sid-4' } }
            let(:list) { [elle, later] }
            let(:id) { 'sid-4' }

            it('prefers the session id match') { expect(found).to eq(later) }
          end

          context 'when no job has the id' do
            let(:id) { 'sid-9' }

            it('finds no job for an unknown id') { expect(found).to be_nil }
          end
        end
      end
    end
  end
end
