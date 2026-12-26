require_relative '../../../lib/dude/bin'
require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/resume_flags'
require_relative '../../../lib/dude/job/find'

describe Dude::Dudes::ResumeFlags do
  include RR::DSL

  let(:registry) do
    Object.new.tap { |roster| stub(roster).known_rows { {} } }
  end
  let(:claude) { '/fixture' }
  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:first) { "#{claude}/.claude/jobs/1a2b3c4d/state.json" }
  let(:other) { "#{claude}/.claude/jobs/9f8e7d6c/state.json" }
  let(:jobs) do
    {
      first => { 'sessionId' => session, 'respawnFlags' => [] },
      other => {
        'sessionId' => session,
        'respawnFlags' => ['--dangerously-skip-permissions']
      }
    }
  end

  before do
    stub(Dir).home { claude }
    stub(Dir).glob("#{claude}/.claude/jobs/*/state.json") { jobs.keys }
    stub(File).read { |path| JSON.generate(jobs.fetch(path)) }
  end

  it 'gives no skip flag because the first job of the session wins' do
    expect(described_class.flags('robin', registry, session)).to eq([])
  end
end
