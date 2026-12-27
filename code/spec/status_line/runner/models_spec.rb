require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/runner'
require_relative '../../examples/shared'

describe Dude::StatusLine::Runner, 'models' do
  include RR::DSL
  include_context 'made-up home'

  let(:path) { File.join(ENV.fetch('HOME'), 'session.jsonl') }
  let(:input) do
    {
      'session_id' => 'sid', 'context_window' => {}, 'rate_limits' => {},
      'model' => { 'id' => 'claude-opus-5' }, 'transcript_path' => path
    }
  end

  before do
    line = JSON.generate(message: { model: 'claude-opus-5', id: 'msg-1' })
    File.write(path, "#{line}\n")
  end

  it 'draws the models from the saved state without reading the log' do
    dont_allow(Dude::Transcript::RequestCounter).new
    models = { 'counts' => { 'opus' => 3 } }
    sut = described_class.new(input.to_json, models: models)

    expect(sut.draw(%w[models])).to include('🎭')
  end

  it 'draws no models before the first tick' do
    expect(described_class.new(input.to_json).draw(%w[models])).to eq('🎭')
  end

  it 'saves the models state of the tick in the bar snapshot' do
    expect { described_class.new(input.to_json).run }.to output.to_stdout

    saved = Dude::StatusLine::BarSnapshot.read('sid')

    expect(saved['models']['counts']).to eq('opus' => 1)
  end

  it 'reads no log on an enterprise account' do
    dont_allow(Dude::Transcript::RequestCounter).new
    sut = described_class.new(input.merge('rate_limits' => nil).to_json)

    expect(sut.send(:counts, %w[models], true)).to eq({})
  end

  it 'reads no log when the models piece is off' do
    dont_allow(Dude::Transcript::RequestCounter).new

    bar = described_class.new(input.to_json)
    expect(bar.draw(%w[context], tick: true)).to be_a(String)
  end

  it 'keeps the saved models state when the models piece is off' do
    saved = { 'files' => {}, 'counts' => { 'opus' => 3 } }
    sut = described_class.new(input.to_json, models: saved)
    sut.draw(%w[context], tick: true)

    expect(sut.send(:requests).state).to eq(saved)
  end

  it 'draws the bar past a log line that is not valid UTF-8' do
    File.write(path, "\xff\xfe\n".b, mode: 'a')

    expect { described_class.new(input.to_json).run }
      .not_to output(/ERROR/).to_stdout
  end
end
