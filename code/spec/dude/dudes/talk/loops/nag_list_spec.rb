require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/nag_list'

module Dude
  module Dudes
    describe Talk::Loops::NagList do
      let(:sut) { described_class.new }
      let(:agents) { Object.new }
      let(:home) { '/fixture/home' }
      let(:jobs) { "#{home}/.claude/jobs" }
      let(:now) { Time.utc(2026, 12, 16, 20) }
      let(:texts) { job }
      let(:all_rows) { [] }
      let(:updated) { '2026-12-16T19:00:00.000Z' }
      let(:started) { 1_797_444_536_150 }
      let(:path) { '/fixture/b/state.json' }
      let(:sonos) { ['1  sonos  1h  stuck'] }
      let(:nag) { ['1  nag  1h  stuck'] }
      let(:got) { sut.call(sut.rows) }

      before do
        stub(Env).home { home }
        stub(Files).glob("#{jobs}/*/state.json") do
          texts.keys.grep(/state\.json\z/)
        end
        texts.each { |path, text| stub(Files).read(path) { text } }
        stub(Clock).now { now }
        stub(Claude::Agents).new { agents }
        stub(agents).rows('--all') { all_rows }
      end

      def job(dir: 'a1b2c3d4', name: 'sonos', state: 'blocked',
        updated_at: updated, detail: 'stuck', needs: nil)
        data = {
          'sessionId' => "#{dir}-4222-8333-444455556666",
          'state' => state,
          'name' => name,
          'updatedAt' => updated_at,
          'detail' => detail,
          'needs' => needs
        }
        { "#{jobs}/#{dir}/state.json" => JSON.generate(data) }
      end

      describe 'picked rows' do
        let(:picked) { [['moss.pike', '2d', 'login', path, false]] }
        let(:want) { ['1  moss.pike  2d  login'] }
        let(:got) { sut.call(picked) }

        it('lists only the picked rows') { expect(got).to eq(want) }
      end

      describe 'padding' do
        let(:picked) {
          [
            ['sonos', '1h', 'stuck', path, false],
            ['nag', '10d', 'login', path, false]
          ]
        }
        let(:want) { ['1  sonos  1h   stuck', '2  nag    10d  login'] }
        let(:got) { sut.call(picked) }

        it('pads name and age to the widest row') { expect(got).to eq(want) }
      end

      describe 'numbering' do
        let(:picked) { Array.new(10) { ['n', '1h', 'x', path, false] } }
        let(:want) { '1   n  1h  x' }
        let(:got) { sut.call(picked).first }

        it('pads numbers to the count of rows') { expect(got).to eq(want) }
      end

      describe 'blocked jobs' do
        it('lists one numbered row') { expect(got).to eq(sonos) }
      end

      describe 'a blocked job whose detail is a compact summary' do
        let(:texts) { job(detail: summary) }
        let(:summary) do
          'Summary. If you need specific details from before compaction'
        end

        it('leaves out the job') { expect(got).to eq([]) }
      end

      describe 'a blocked job whose detail starts with Summary:' do
        let(:texts) { job(detail: 'Summary: State: a compact summary') }

        it('leaves out the job') { expect(got).to eq([]) }
      end

      describe 'a job that is not blocked' do
        %w[done working].each do |state|
          context "when it is #{state}" do
            let(:texts) do
              job.merge(job(dir: 'b2c3d4e5', name: 'other', state:))
            end

            it('leaves out the job') { expect(got).to eq(sonos) }
          end
        end
      end

      describe 'a job file that is not state.json' do
        let(:texts) do
          job.merge(
            "#{jobs}/b2c3d4e5/other.json" => JSON.generate(
              'state' => 'blocked', 'name' => 'other', 'updatedAt' => updated
            )
          )
        end

        it('leaves out the other file') { expect(got).to eq(sonos) }
      end

      describe 'a job with no name' do
        let(:all_rows) { [{ 'id' => 'a1b2c3d4', 'name' => 'nag' }] }
        let(:texts) { job(name: nil) }

        it('takes the name from claude agents') { expect(got).to eq(nag) }
      end

      describe 'a job with a name of its own' do
        let(:all_rows) { [{ 'id' => 'a1b2c3d4', 'name' => 'nag' }] }

        it('keeps the name from the job') { expect(got).to eq(sonos) }
      end

      describe 'a job with no name and no agent row' do
        let(:texts) { job(name: nil) }

        it('has no name') { expect(sut.names(nil)).to eq([nil]) }
      end

      describe 'a session waiting on a prompt' do
        let(:all_rows) {
          [
            {
              'id' => 'a1b2c3d4', 'name' => 'nag ⑂ plum', 'status' => 'waiting',
              'waitingFor' => 'permission prompt',
              'startedAt' => 1_797_444_536_150
            }
          ]
        }
        let(:want) do
          ['1  nag ⑂ plum  1h  permission prompt: approve Bash: ls']
        end

        let(:texts) do
          job(
            dir: 'a1b2c3d4', name: 'nag ⑂ plum', state: 'working',
            detail: 'Running plum Checks tick', needs: 'approve Bash: ls'
          )
        end

        it('lists the prompt and the needs text') { expect(got).to eq(want) }
      end

      describe 'a waiting session with no job file' do
        let(:all_rows) {
          [
            {
              'id' => 'f0e1d2c3', 'name' => 'nag ⑂ plum', 'status' => 'waiting',
              'waitingFor' => 'permission prompt', 'startedAt' => started
            }
          ]
        }
        let(:want) { '1  nag ⑂ plum  1h  permission prompt: ' }

        before do
          stub(Files).read("#{jobs}/f0e1d2c3/state.json") { raise Files::Gone }
        end

        it('lists its prompt and no needs') { expect(got.first).to eq(want) }
      end

      describe 'a job both blocked and waiting' do
        let(:all_rows) {
          [{ 'id' => 'a1b2c3d4', 'name' => 'sonos', 'status' => 'waiting' }]
        }

        it('is listed once') { expect(got).to eq(['1  sonos  1h  : ']) }
      end

      describe 'a job with bad JSON' do
        let(:texts) { job.merge("#{jobs}/bad/state.json" => '{') }

        it('is skipped') { expect(got).to eq(sonos) }
      end

      describe 'rows sorted by name' do
        let(:texts) { job.merge(job(dir: 'b2c3d4e5', name: 'alpha')) }

        let(:names) { got.map { |line| line.split.first(2) } }
        let(:want) { [%w[1 alpha], %w[2 sonos]] }

        it('puts the name first') { expect(names).to eq(want) }
      end

      describe 'two jobs with one name' do
        let(:all_rows) {
          [
            {
              'id' => '00000000', 'name' => 'sonos', 'status' => 'waiting',
              'waitingFor' => 'x', 'startedAt' => started
            }
          ]
        }
        let(:want) { ['1  sonos  1h  x: ', '2  sonos  1h  stuck'] }

        before do
          stub(Files).read("#{jobs}/00000000/state.json") { raise Files::Gone }
        end

        it('orders them by path') { expect(got).to eq(want) }
      end

      describe 'no rows' do
        let(:got) { sut.call([]) }

        it('lists nothing') { expect(got).to eq([]) }
      end

      describe 'age in minutes' do
        let(:updated) { '2026-12-16T19:55:00.000Z' }
        let(:want) { ['1  sonos  5m  stuck'] }

        it('shows minutes under an hour') { expect(got).to eq(want) }
      end

      describe 'age just under an hour' do
        let(:updated) { '2026-12-16T19:00:01.000Z' }
        let(:want) { ['1  sonos  59m  stuck'] }

        it('shows 59 minutes') { expect(got).to eq(want) }
      end

      describe 'age in days' do
        let(:updated) { '2026-12-14T20:00:00.000Z' }
        let(:want) { ['1  sonos  2d  stuck'] }

        it('shows days from two days ago') { expect(got).to eq(want) }
      end

      describe 'age of exactly one day' do
        let(:updated) { '2026-12-15T20:00:00.000Z' }
        let(:want) { ['1  sonos  1d  stuck'] }

        it('shows one day') { expect(got).to eq(want) }
      end

      describe 'age just under one day' do
        let(:updated) { '2026-12-15T20:00:01.000Z' }
        let(:want) { ['1  sonos  23h  stuck'] }

        it('shows 23 hours') { expect(got).to eq(want) }
      end

      describe 'a job with no update time' do
        let(:all_rows) {
          [{ 'id' => 'a1b2c3d4', 'name' => 'sonos', 'startedAt' => started }]
        }

        let(:texts) { job(updated_at: nil) }

        it('takes the age from the start') { expect(got).to eq(sonos) }
      end

      describe 'reads' do
        context 'when a blocked job is listed' do
          before { mock(agents).rows('--all') { all_rows } }

          it('reads the agents once') { got }
        end
      end

      describe '#names' do
        let(:names) { sut.names(nil) }

        it('gives the name of each blocked job') do
          expect(names).to eq(['sonos'])
        end
      end

      describe '#clear' do
        let(:remover) { Object.new }
        let(:picked) {
          [['sonos', '1h', 'stuck', "#{jobs}/a1b2c3d4/state.json", false]]
        }
        let(:attach) { "nags: 1 waits on a prompt, attach to answer\n" }
        let(:error) { 'no nag 9' }

        let(:lines) { sut.call(picked) }

        before { stub(Talk::Loops::NagRemove).new(picked, lines) { remover } }

        context 'when a blocked nag is cleared' do
          let(:run) { sut.clear(picked, [1]) }

          before do
            stub(remover).call([1]) { lines }
            mock(Terminal).puts(lines.first)
          end

          it('returns true') { expect(run).to be true }
        end

        context 'when a waiting nag is cleared' do
          let(:run) { sut.clear(picked, [1]) }

          before do
            stub(remover).call([1]) { [attach.chomp] }
            mock(Terminal).puts(attach.chomp)
          end

          it('prints attach line') { run }
        end

        context 'when a nag number is not listed' do
          let(:run) { sut.clear(picked, [9]) }

          before do
            stub(remover).call([9]) do
              raise Talk::Loops::NagRemove::Error, error
            end
            mock(Terminal).warn(error)
          end

          it('prints the error') { run }

          context 'when stderr is silent' do
            it('returns false') { expect(run).to be false }
          end
        end
      end
    end
  end
end
