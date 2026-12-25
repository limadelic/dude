require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/requests'
require 'tmpdir'

describe Dude::StatusLine::Requests do
  include RR::DSL

  let(:path) { File.join(Dir.mktmpdir('requests'), 'session.jsonl') }
  let(:session) { { 'transcript_path' => path } }

  def request(id)
    "#{JSON.generate(message: { model: 'claude-opus-5', id: id })}\n"
  end

  it 'counts the whole log on the first tick' do
    File.write(path, request('msg-1') + request('msg-2'))

    expect(described_class.new(session).tick).to eq('opus' => 2)
  end

  it 'counts only the new requests on the next tick' do
    File.write(path, request('msg-1'))
    requests = described_class.new(session)
    requests.tick
    File.write(path, request('msg-2'), mode: 'a')

    expect(requests.tick).to eq('opus' => 2)
  end

  it 'keeps the state of the last tick for the next draw' do
    File.write(path, request('msg-1'))
    first = described_class.new(session)
    first.tick
    later = described_class.new(session, first.state)

    expect(later.counts).to eq('opus' => 1)
  end

  it 'shows the saved counts without reading the log' do
    dont_allow(Dude::Transcript::RequestCounter).new

    state = { 'counts' => { 'haiku' => 3 } }

    expect(described_class.new(session, state).counts).to eq('haiku' => 3)
  end

  it 'shows no counts without a saved state' do
    expect(described_class.new(session, 'broken').counts).to eq({})
  end

  it 'counts nothing without a transcript path' do
    expect(described_class.new({}).tick).to eq({})
  end
end
