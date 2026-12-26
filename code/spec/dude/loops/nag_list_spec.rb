require_relative '../../spec_helper'
require_relative '../../../lib/dude/loops/nag_list'

describe Dude::Loops::NagList do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:agents) { Object.new }
  let(:home) { '/fixture/home' }
  let(:jobs) { "#{home}/.claude/jobs" }
  let(:now) { Time.utc(2026, 12, 16, 20) }
  let(:files) { {} }
  let(:all_rows) { [] }
  let(:updated) { '2026-12-16T19:00:00.000Z' }

  before do
    stub(Dir).home { home }
    stub(Dir).glob { |pattern|
      files.keys.select { |path|
        File.fnmatch(pattern, path)
      }
    }
    stub(File).read { |path| files.fetch(path) }
    stub(Time).now { now }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows { all_rows }
    job(dir: 'a1b2c3d4', name: 'sonos')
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
    files["#{jobs}/#{dir}/state.json"] = JSON.generate(data)
  end

  describe 'picked rows' do
    let(:picked) {
      [['moss.pike', '2d', 'login', '/fixture/b/state.json', false]]
    }

    it 'lists only the picked rows, numbered from 1' do
      expect(sut.call(picked)).to eq(['1  moss.pike  2d  login'])
    end
  end

  describe 'blocked jobs' do
    it 'lists one numbered row with name, age and detail' do
      expect(sut.call).to eq(['1  sonos  1h  stuck'])
    end
  end

  describe 'a job that is not blocked' do
    before { job(dir: 'b2c3d4e5', name: 'done one', state: 'done') }

    it 'is left out' do
      expect(sut.call).to eq(['1  sonos  1h  stuck'])
    end
  end

  describe 'a job with no name' do
    let(:all_rows) { [{ 'id' => 'a1b2c3d4', 'name' => 'nag' }] }

    before { job(dir: 'a1b2c3d4', name: nil) }

    it 'takes the name from claude agents' do
      expect(sut.call).to eq(['1  nag  1h  stuck'])
    end
  end

  describe 'a session waiting on a prompt (nag ⑂ plum)' do
    let(:all_rows) {
      [
        {
          'id' => 'a1b2c3d4', 'name' => 'nag ⑂ plum', 'status' => 'waiting',
          'waitingFor' => 'permission prompt', 'startedAt' => 1_797_444_536_150
        }
      ]
    }

    before do
      job(
        dir: 'a1b2c3d4', name: 'nag ⑂ plum', state: 'working',
        detail: 'Running plum Checks tick', needs: 'approve Bash: ls'
      )
    end

    it 'is listed with the prompt and the needs text' do
      expect(sut.call)
        .to eq(
          ['1  nag ⑂ plum  1h  permission prompt: approve Bash: ls']
        )
    end
  end

  describe 'a job with bad JSON' do
    before { files["#{jobs}/bad/state.json"] = '{' }

    it 'is skipped' do
      expect(sut.call).to eq(['1  sonos  1h  stuck'])
    end
  end

  describe 'rows sorted by name' do
    before { job(dir: 'b2c3d4e5', name: 'alpha') }

    it 'puts the name first' do
      expect(
        sut.call.map { |line|
          line.split.first(2)
        }
      ).to eq([%w[1 alpha], %w[2 sonos]])
    end
  end

  describe 'age in minutes' do
    let(:updated) { '2026-12-16T19:55:00.000Z' }

    it 'shows minutes under an hour' do
      expect(sut.call).to eq(['1  sonos  5m  stuck'])
    end
  end

  describe 'age in days' do
    let(:updated) { '2026-12-14T20:00:00.000Z' }

    it 'shows days from two days ago' do
      expect(sut.call).to eq(['1  sonos  2d  stuck'])
    end
  end

  describe '#names' do
    it 'gives the name of each blocked job' do
      expect(sut.names(nil)).to eq(['sonos'])
    end
  end

  describe '#clear' do
    let(:remover) { Object.new }
    let(:picked) {
      [['sonos', '1h', 'stuck', "#{jobs}/a1b2c3d4/state.json", false]]
    }

    before { stub(Dude::Loops::NagRemove).new(picked) { remover } }

    context 'when a blocked nag is cleared' do
      before { stub(remover).call([1]) { [] } }

      it 'returns true' do
        expect(sut.clear(picked, [1])).to be true
      end
    end

    context 'when a waiting nag is cleared' do
      before do
        stub(remover).call([1]) {
          ['nags: 1 waits on a prompt, attach to answer']
        }
      end

      it 'prints the attach line' do
        expect { sut.clear(picked, [1]) }
          .to output(
            "nags: 1 waits on a prompt, attach to answer\n"
          ).to_stdout
      end
    end

    context 'when a nag number is not listed' do
      before do
        stub(remover).call([9]) do
          raise Dude::Loops::NagRemove::Error, 'nags error: no nag 9'
        end
      end

      it 'prints the error and returns false' do
        expect do
          expect(sut.clear(picked, [9])).to be false
        end.to output("nags error: no nag 9\n").to_stderr
      end
    end
  end
end
