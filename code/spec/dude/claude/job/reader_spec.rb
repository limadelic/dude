require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/claude/job/reader'

module Dude
  module Claude
    module Job
      describe Reader do
        let(:sut) { described_class.new }
        let(:jobs) { sut.call }
        let(:home) { '/fixture/home' }
        let(:files) { { path('nag') => JSON.generate(state) } }
        let(:state) do
          {
            'name' => 'nag', 'cwd' => '/fixture/nag', 'color' => 'red',
            'createdAt' => '2026-12-01', 'sessionId' => 'sid-1',
            'resumeSessionId' => 'sid-0'
          }
        end
        let(:row) do
          {
            dir: "#{home}/.claude/jobs/nag", cwd: '/fixture/nag', name: 'nag',
            createdAt: '2026-12-01', color: 'red', sessionId: 'sid-1',
            resumeSessionId: 'sid-0'
          }
        end

        before do
          stub(Env).home { home }
          stub(Files).glob("#{home}/.claude/jobs/*/state.json") { files.keys }
          files.each { |file, text| stub(Files).read(file) { text } }
        end

        def path(name)
          "#{home}/.claude/jobs/#{name}/state.json"
        end

        def job(name, status, created)
          JSON.generate(
            'name' => name, 'state' => status, 'createdAt' => created
          )
        end

        def names
          jobs.map { |item| item[:name] }
        end

        it('maps a state.json to a job row') { expect(jobs.first).to eq(row) }

        it('loads one job per state.json') { expect(names).to eq(['nag']) }

        context 'with more than one job' do
          let(:order) { %w[new old gone] }
          let(:files) do
            {
              path('a') => job('gone', 'stopped', '2026-12-09'),
              path('b') => job('old', 'done', '2026-12-01'),
              path('c') => job('new', 'working', '2026-12-02')
            }
          end

          it('gives the newest first, stopped last') do
            expect(names).to eq(order)
          end
        end

        context 'with a job that has no createdAt' do
          let(:order) { %w[dated nameless] }
          let(:files) do
            {
              path('a') => job('nameless', 'working', nil),
              path('b') => job('dated', 'working', '2026-12-02')
            }
          end

          it('puts a job with no createdAt last') { expect(names).to eq(order) }
        end

        context 'with a state.json that does not parse' do
          let(:files) do
            {
              path('nag') => JSON.generate(state),
              path('broken') => '{ not json'
            }
          end

          it('skips the bad file and keeps the rest') do
            expect(names).to eq(['nag'])
          end
        end
      end
    end
  end
end
