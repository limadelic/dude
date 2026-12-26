require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/stop'

describe Dude::Dudes::Sleep::Stop do
  include RR::DSL

  let(:sut) { described_class.new('robin', session) }
  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:job) { '1a2b3c4d' }
  let(:cwd) { '/fixture/dom/robin' }
  let(:live) do
    [
      {
        'name' => 'robin', 'sessionId' => session, 'id' => job,
        'cwd' => cwd, 'pid' => 4242
      }
    ]
  end
  let(:unset) do
    {
      'ANTHROPIC_MODEL' => nil,
      'CLAUDE_CODE_SUBAGENT_MODEL' => nil
    }
  end
  let(:ok) { true }
  let(:status) { Object.new }
  let(:out) { "stopped #{job}\n" }
  let(:err) { '' }

  before do
    stub(Dude::Launch::Child).capture2('claude', 'agents', '--json') do
      [JSON.generate(live), '', status]
    end
    stub(Dude::Launch::Child).capture3(
      unset, 'claude', 'stop', job, chdir: '.'
    ) do
      [out, err, status]
    end
    stub(status).success? { ok }
  end

  it 'stops the live session by its job id with no folder' do
    mock(Dude::Launch::Child).capture3(
      unset, 'claude', 'stop', job, chdir: '.'
    ) do
      [out, err, status]
    end
    sut.call
  end

  context 'when the session is not live' do
    let(:live) { [] }

    it 'does nothing' do
      dont_allow(Dude::Launch::Child).capture3
      sut.call
    end
  end

  context 'when a block is given' do
    it 'yields once, just before it stops the session' do
      calls = []
      stub(Dude::Launch::Child).capture3(
        unset, 'claude', 'stop', job, chdir: '.'
      ) do
        calls << :stop
        [out, err, status]
      end
      sut.call { calls << :yield }
      expect(calls).to eq(%i[yield stop])
    end

    context 'when the session is not live' do
      let(:live) { [] }

      it 'does not yield' do
        dont_allow(Dude::Launch::Child).capture3
        expect { |block| sut.call(&block) }.not_to yield_control
      end
    end
  end

  context 'when the live session has no job' do
    let(:live) do
      [
        {
          'name' => 'robin', 'sessionId' => session, 'cwd' => cwd, 'pid' => 4242
        }
      ]
    end

    it 'raises that it has no job and runs nothing' do
      dont_allow(Dude::Launch::Child).capture3
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed, 'no job')
    end
  end

  context 'when claude fails' do
    let(:ok) { false }
    let(:err) { "starting\nno room ⑂🦦\n" }

    it 'raises the last line that claude printed' do
      expect { sut.call }
        .to raise_error(Dude::Dudes::Claude::Failed, 'no room ⑂🦦')
    end
  end
end
