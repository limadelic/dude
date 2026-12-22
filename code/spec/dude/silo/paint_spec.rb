require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/paint'

describe Dude::Silo::Paint do
  include RR::DSL

  let(:sut) { described_class.new(session_id, color) }
  let(:session_id) { 'sid-1' }
  let(:color) { 'green' }
  let(:jobs) do
    [
      { dir: '/fixture/jobs/fan', sessionId: 'sid-1', resumeSessionId: nil },
      { dir: '/fixture/jobs/owl', sessionId: 'sid-2', resumeSessionId: 'sid-3' }
    ]
  end
  let(:reader) { Object.new }
  let(:file) { Object.new }
  let(:calls) { [] }

  before do
    stub(Dude::Job::Reader).new { reader }
    stub(reader).call { jobs }
    stub(Dude::Job::StateFile).new('/fixture/jobs/fan/state.json', backup: false) { file }
    stub(file).merge { |changes| calls << [:merge, changes] }
    stub(file).remove { |key| calls << [:remove, key] }
  end

  describe '#call' do
    it 'merges the color into the state file of the session' do
      expect(sut.call).to be(true)
      expect(calls).to eq([[:merge, { 'color' => 'green' }]])
    end

    context 'when the color is default' do
      let(:color) { 'default' }

      it 'removes the color from the state file' do
        expect(sut.call).to be(true)
        expect(calls).to eq([[:remove, 'color']])
      end
    end

    context 'when the session is the resume session of a job' do
      let(:session_id) { 'sid-3' }

      before do
        stub(Dude::Job::StateFile).new('/fixture/jobs/owl/state.json', backup: false) { file }
      end

      it 'paints the job of that session' do
        expect(sut.call).to be(true)
        expect(calls).to eq([[:merge, { 'color' => 'green' }]])
      end
    end

    context 'when no job has the session' do
      let(:session_id) { 'sid-9' }

      it 'paints nothing and returns false' do
        expect(sut.call).to be(false)
        expect(calls).to eq([])
      end
    end

    context 'when the session is nil' do
      let(:session_id) { nil }
      let(:jobs) do
        [{ dir: '/fixture/jobs/fan', sessionId: nil, resumeSessionId: nil }]
      end

      it 'paints nothing and returns false' do
        expect(sut.call).to be(false)
        expect(calls).to eq([])
      end
    end
  end
end
