require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/bar_snapshot'

describe Dude::StatusLine::BarSnapshot do
  let(:dir) { Dir.mktmpdir('bars') }
  let(:session) { { 'session_id' => 'abc-123' } }

  it 'saves the input and the window under the session id' do
    described_class.save(session, '{"a":1}', '180000', {}, dir)

    expect(described_class.read('abc-123', dir))
      .to eq(
        'input' => '{"a":1}', 'window' => '180000', 'log' => {}, 'models' => {}
      )
  end

  it 'saves the models state under its own key' do
    models = { 'counts' => { 'opus' => 2 } }
    described_class.save(session, '{}', nil, {}, dir, models: models)

    expect(described_class.read('abc-123', dir)['models']).to eq(models)
  end

  it 'saves nothing for a session id with a dot' do
    described_class.save({ 'session_id' => '../x' }, '{}', nil, {}, dir)

    expect(Dir.children(dir)).to be_empty
  end

  it 'saves nothing without a session' do
    described_class.save(nil, '{}', nil, {}, dir)

    expect(Dir.children(dir)).to be_empty
  end

  it 'reads nothing for an id that is not saved' do
    expect(described_class.read('nope', dir)).to be_nil
  end

  it 'reads nothing for an invalid id' do
    expect(described_class.read('../x', dir)).to be_nil
  end

  it 'reads nothing from a broken file' do
    File.write(File.join(dir, 'abc.json'), '{not json')

    expect(described_class.read('abc', dir)).to be_nil
  end

  it 'does not raise when the folder cannot be written' do
    blocker = File.join(dir, 'file')
    File.write(blocker, '')

    expect(described_class.save(session, '{}', nil, {}, blocker)).to be_nil
  end
end
